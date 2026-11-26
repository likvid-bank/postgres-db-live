# postgres-db-live

This repository holds the building block code of the "Postgres DB" connector for the Likvid Bank
demo platform on meshStack.

A coding agent writes the code live during a demo, in the folder `buildingblock/`. One order of the
building block creates a PostgreSQL database on a shared STACKIT PostgreSQL Flex instance and
writes the credentials as the Secret `postgres` into the application's Kubernetes namespace.

The repository is temporary. It is deleted after the demo.
