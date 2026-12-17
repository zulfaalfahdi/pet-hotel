#!/bin/bash

NAME=zulfa
LUCKY=3333
RG=rg-floor-$NAME
ST=storeroom$NAME$LUCKY
DOMAIN=$(az rest --method get --url https://graph.microsoft.com/v1.0/domains --query "value[?isDefault].id" -o tsv)
FLOOR=$(az group show -n $RG --query id -o tsv)
STOREROOM=$(az storage account show -n $ST -g $RG --query id -o tsv)
echo "Floor: $RG | Storage room: $ST | Domain: $DOMAIN"
FRIDGE=$(az storage account show -n $ST -g $RG --query id -o tsv)/blobServices/default/containers/fridge

read -s -p "Temporary password for new staff: " PW; echo

# 1. Accountant
az ad user create --display-name "Zulfa Accountant" --user-principal-name accountant.zulfa@$DOMAIN \
  --password "$PW" --force-change-password-next-sign-in true -o table
az role assignment create --assignee accountant.zulfa@$DOMAIN \
  --role "Cost Management Reader" --scope $FLOOR -o table

# 2. Food inspector
az ad user create --display-name "Zulfa Inspector" --user-principal-name inspector.zulfa@$DOMAIN \
  --password "$PW" --force-change-password-next-sign-in true -o table
az role assignment create --assignee inspector.zulfa@$DOMAIN \
  --role "Reader" --scope $STOREROOM -o table
az role assignment create --assignee inspector.zulfa@$DOMAIN \
  --role "Storage Blob Data Reader" --scope $FRIDGE -o table

# 3. Manager
az ad user create --display-name "Zulfa Manager" --user-principal-name manager.zulfa@$DOMAIN \
  --password "$PW" --force-change-password-next-sign-in true -o table
az role assignment create --assignee manager.zulfa@$DOMAIN \
  --role "Contributor" --scope $STOREROOM -o table
