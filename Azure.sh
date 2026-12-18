# RESOURCE-GROUP - Variable declarations
resourceGroupName="test-rg-nacho"       # <resource-group>
location="eastus2"                # <region>

az group create --name $resourceGroupName --location $location



# VIRTUAL NETWORK - Variable declarations
virtualNetworkName="vnet-1-nacho"       # <virtual-network>
resourceGroupName="test-rg-nacho"       # <resource-group>
subnetName="subnet-1-nacho"             # <subnet>

az network vnet create --name $virtualNetworkName --resource-group $resourceGroupName --address-prefix 10.0.0.0/16 --subnet-name $subnetName --subnet-prefixes 10.0.0.0/24