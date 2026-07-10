create table if not exists rag_dead_letters (
  id uuid primary key default gen_random_uuid(),
  workflow_name text,
  node_name text,
  error_message text,
  execution_id text,
  payload jsonb,
  created_at timestamptz default now()
);
