#!/bin/bash
docker build -t deadlock-analyzer .
docker tag deadlock-analyzer rawanalkhalawi/deadlock-analyzer:v1.1
docker push rawanalkhalawi/deadlock-analyzer:v1.1
