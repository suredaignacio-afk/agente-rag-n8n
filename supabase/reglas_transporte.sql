-- Tabla y función de búsqueda para el RAG del proyecto final
-- Embeddings: gemini-embedding-001 (3072 dimensiones)
-- Pegar en Supabase > SQL Editor > Run

create extension if not exists vector;

create table if not exists reglas_transporte (
  id bigserial primary key,
  content text,          -- texto del fragmento del manual
  metadata jsonb,        -- datos del archivo de origen
  embedding vector(3072) -- vector generado por gemini-embedding-001
);

create or replace function match_reglas (
  query_embedding vector(3072),
  match_count int default null,
  filter jsonb default '{}'
) returns table (id bigint, content text, metadata jsonb, similarity float)
language plpgsql
as $$
#variable_conflict use_column
begin
  return query
  select id, content, metadata,
    1 - (reglas_transporte.embedding <=> query_embedding) as similarity
  from reglas_transporte
  where metadata @> filter
  order by reglas_transporte.embedding <=> query_embedding
  limit match_count;
end;
$$;

-- Sin acceso desde la API pública; n8n usa la clave de servicio
alter table reglas_transporte enable row level security;
