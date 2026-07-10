-- RAG Motorika database schema
-- PostgreSQL / Supabase

create extension if not exists "pgcrypto";

create table if not exists rag_organizations (
  id uuid primary key default gen_random_uuid(),
  org_key text not null unique,
  name text not null,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

insert into rag_organizations (org_key, name, status)
values ('demo_autoservice', 'Motorika Demo Autoservice', 'active')
on conflict (org_key) do update set
  name = excluded.name,
  status = excluded.status,
  updated_at = now();

create table if not exists rag_documents (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rag_organizations(id),
  source_key text not null,
  title text not null,
  file_name text,
  file_sha256 text,
  version int not null,
  status text not null check (status in ('processing', 'active', 'replaced', 'deleted', 'failed')),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, source_key, version)
);

create index if not exists rag_documents_org_source_status_idx
on rag_documents (org_id, source_key, status);

create table if not exists rag_chunks (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rag_organizations(id),
  document_id uuid not null references rag_documents(id),
  qdrant_point_id uuid,
  source_key text not null,
  chunk_index int not null,
  content_hash text not null,
  text_content text not null,
  text_preview text,
  status text not null check (status in ('active', 'deleted')),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists rag_chunks_document_chunk_idx
on rag_chunks (document_id, chunk_index);

create index if not exists rag_chunks_org_source_status_idx
on rag_chunks (org_id, source_key, status);

create table if not exists rag_queries (
  id uuid primary key default gen_random_uuid(),
  org_id uuid references rag_organizations(id),
  question_text text not null,
  status text,
  decision text,
  answer_text text,
  confidence numeric,
  used_sources jsonb not null default '[]'::jsonb,
  agent_output jsonb not null default '{}'::jsonb,
  reason text,
  finished_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists rag_tickets (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rag_organizations(id),
  rag_query_id uuid references rag_queries(id),
  status text not null default 'open',
  reason text,
  assigned_to text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists rag_knowledge_gaps (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rag_organizations(id),
  question_text text not null,
  reason text,
  frequency int not null default 1,
  status text not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
