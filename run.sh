#!/bin/sh

if [ ! -f ./Config/Config.json ]; then
    cp ./Config/DefaultConfig.json ./Config/Config.json
    echo "Created a Config.json in the ./Config folder for you. Please edit it accordingly."
elif [ ! -f ./.env ]; then
    cp ./env.tpl ./.env
    echo "Created a .env in the current folder for you. Please fill in the needed parameters."
else
    chmod a+w Logs
    docker-compose up -d --build
fi
