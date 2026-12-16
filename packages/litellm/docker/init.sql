-- Only run by the bundled PostgreSQL image on an empty data directory.
\getenv app_password LITELLM_DATABASE_PASSWORD
CREATE ROLE litellm LOGIN PASSWORD :'app_password';
ALTER DATABASE litellm OWNER TO litellm;
