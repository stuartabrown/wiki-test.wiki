# Docker development environment for EPS

A local development environment has now been added based on docker containers,
this document describes this system and its use.

# AWS Workspace users

At the time of writing docker does not work in AWS workspaces so the normal
local dev needs to be used for these users.

# Why use docker

This allows us to provide a consistent development environment across developers
and will allow us to avoid some common issues. It also allows us to easily
introduce further non components that are not reliant on AWS infrastructure
locally like redis cache.

# System folder locations.

1) Documentation - you are looking at it and it is in oup-common-front/documentation/docker/readme.md
2) npm commands - these are in oup-common-front/package.json
3) Scripts- these are stored in oup-common-front/tools
4) Docker config files - these are stored in oup-common-front/docker

# Quick start guide

If you haven't done it recently you will need to get the latest develop and run
'npm install' in oup-common-front. This will install 'run-script-os' which
allows cross OS scripting to be simplified.

Type:

    npm run docker:dev up

This will do an initial install of EPS node_modules and bring the front end
(client), lambda's and redis containers up. The system used docker volumes to
store node_modules as they are in a unix format but all other local source
files are mounted to the local file system.

This script leaves you in a log tailing mode, type ctrl-c to exit (docker
containers will still continue)

# Quick stop guide

If you have started the containers to stop them:

Type:

    npm run docker:dev down

# Help!

Type:

    npm run docker:dev

This will show you the available commands as follows:

    Usage:

        npm run docker:dev clear    to clear all node module folders
        npm run docker:dev install  to install eps node module folders
        npm run docker:dev up       to bring eps up
        npm run docker:dev down     to bring eps down
        npm run docker:dev prune    to clean-up
        npm run docker:dev logs     to follow docker logs
        npm run docker:dev bash     to enter bash on docker client container

# docker:dev clear

This does the following:

1) Removes the oup-common-front/node_modules folder
2) Removes the oup-common-front/lambda/node_modules folder
3) Clears the general node cache

This is usefully if you are getting strange issues but be warned this removes
everything so an install after this will take longer.

# docker:dev install

This script does an npm install into a docker volume, this persists between
container runs. This process is automatically run if not volumes exist but will
need to be manually repeated if you make changes.

Two volumes are created for eps
    docker-client       mapped to oup-common-front/node_modules in the client container
    docker-lambda       mapped to oup-common-front/lambda/node_modules in the lambda container

# docker:dev up

This brings up the client (front end), lambda and redis containers. It will also
run an install if the volumes mentioned above are not found.

The front end will be served on http://localhost:7700 as normal.
The APIs will be served on http://localhost:7800 as normal.
Redis will be served on The http://localhost:6379.

# docker:dev down

This brings the containers down.

# docker:dev prune

This removes orphaned non running containers and volumes.

# docker:dev logs

This does a tail of the docker logs and continues showing updates, ctrl-c to exit.

# docker:dev bash

This enters a bash prompt on the client container (if both running) or the
lambda contain if you are running lambda only.

# Running the app separately

The above is for combined EPS with client (frontend), lambda and redis however
the containers can be run separately if required just like normal local dev.

to do this just add client of lambda (includes redis).

e.g.

Type:

    npm run docker:dev:client up
    npm run docker:dev:lambda up

All other commands are available for the components.
The above two end up tailing logs so if you want to run both you need to ctrl-c
to exist tailing or run in two windows.

# OS specific scripts

There is no need to OS specific scripts from package.json for example docker:dev
below:

    "docker:dev": "run-script-os",
    "docker:dev:windows": "call tools/eps.bat",
    "docker:dev:nix": "./tools/eps.sh",
    "docker:dev:default": "call tools/eps.bat",

You should run the first one only (docker:dev) and "run-script-os" decides
whether to run the Windows or Unix version.

# Running scripts outside of NPM

You can run all of these script using the scripts in oup-common-front/tools

e.g.

Type:

    tools/eps.bat up    to bring eps up on Windows
    tools/eps.bat down  to bring eps down on Windows
    tools/eps.sh up     to bring eps up on Linux/MacOS
    tools/eps.sh down   to bring eps down on Linux/MacOS

# Issues running on Unix

The .sh files need to have Unix (LF) line endings not Windows (CRLF), if you get
errors in Unix based OS then try converting the line endings on the scripts.

# Docker images

These containers use docker-compose and standard docker images which is the
preference for compatibility however custom docker containers could also be
added if required.

# Extending

Other commands and images could easily be added but please consult an
application architect before doing this.
