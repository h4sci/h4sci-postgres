# Hacking for Science Teaching Example Postgres 

Hacking for Science flavored teaching example for Postgres. Run locally, develop at home and create a setup you can potentially to real webservers like a hetzner VPS. 


## Stack & Example files

- Docker compose with semver postgres image as service
- reachable from host via a postgres client (psql), potentially from a duckdb client
- Assume docker desktop or docker-ce running on the host 

## Style of Slides / Documentation

- use hacking for science logo and style (CSS): https://h4sci.github.io/
- use hacking for science tone: https://h4sci.github.io/blog/
- use revealjs for a modern, browser based presentation 

## Presentation outline

- motivation: why postgres?
  - long term, flexible archive (views, functions, procedures, ...)
  - standard access interface: SQL
  - granular access management (Role, Rows)
  - sharing via server (concurrent access)
- basic, container based setup
  - docker compose
  - volume mounts to persist data
  - port + host (VPN optional)
- example SQL structure
  - long format storage with wide format view
  - 3rd normal form example
  - timeseriesdb: JSON inside an RDBMS
