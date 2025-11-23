-- Create user if not exists
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_user WHERE usename = 'sachinojha') THEN
    CREATE USER sachinojha WITH CREATEDB;
  END IF;
END
$$;

-- Create database
SELECT 'CREATE DATABASE tinylink'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'tinylink')\gexec
