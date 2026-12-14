#!/bin/bash
cd /home/ansible/my-network-automation || exit 1
/usr/bin/ansible-playbook playbooks/1_backup.yml >> /home/ansible/my-network-automation/backup_log.txt 2>&1