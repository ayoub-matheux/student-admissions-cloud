#!/usr/bin/env bash
# Phase 3 - Script-2 : test de charge sur l'ALB (outil alexfernandez/loadtest)
# Usage : ./script-2-loadtest.sh <DNS_ALB>   ex: universite-alb-123.us-east-1.elb.amazonaws.com
# Prerequis : Node.js (CloudShell l'a deja). Lancer depuis CloudShell de preference (bande passante).
set -euo pipefail
ALB="${1:?Donne le DNS de l'ALB}"
npm install -g loadtest 2>/dev/null || sudo npm install -g loadtest
# Charge soutenue ~5 min pour faire monter le CPU > seuil de l'ASG (ex: 50%)
loadtest --rps 1000 -c 500 -k -t 300 "http://$ALB/"
# Pendant le test, dans un 2e onglet CloudShell, suivre la montee en charge :
#   watch -n 20 "aws autoscaling describe-auto-scaling-groups --query 'AutoScalingGroups[].{ASG:AutoScalingGroupName,Voulu:DesiredCapacity,Instances:length(Instances)}' --output table"
# Captures a prendre : sortie loadtest, CPU dans CloudWatch, onglet Activity de l'ASG (nouvelles EC2), Target Group (targets healthy).
