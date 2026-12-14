#!/bin/bash
set -e

KEY_NAME="my-key"

 #==========================================
 # 1. INSTALL TERRAFORM IF NOT PRESENT
 # ==========================================
 if ! command -v terraform &> /dev/null; then
   echo "Terraform not found. Detecting OS..."
     source /etc/os-release
       H="https://"

         if [[ "$ID" == "amzn" ]]; then
             echo "Detected Amazon Linux ($PRETTY_NAME). Installing Terraform..."
                 sudo dnf install -y dnf-plugins-core || sudo yum install -y yum-utils
                     D1="rpm.releases.hashicorp"
                         D2=".com/AmazonLinux/hashicorp.repo"
                             sudo dnf config-manager --add-repo "${H}${D1}${D2}" || sudo yum-config-manager --add-repo "${H}${D1}${D2}"
                                 sudo dnf install -y terraform || sudo yum install -y terraform

                                   elif [[ "$ID" == "ubuntu" || "$ID" == "debian" ]]; then
                                       echo "Detected $PRETTY_NAME. Installing Terraform..."
                                           sudo apt-get update -y
                                               sudo apt-get install -y gnupg software-properties-common curl lsb-release
                                                   D1="apt.releases.hashicorp"
                                                       D2=".com"
                                                           HASHI_URL="${H}${D1}${D2}"
                                                               curl -fsSL "${HASHI_URL}/gpg" | sudo gpg --yes --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
                                                                   echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] ${HASHI_URL} $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
                                                                       sudo apt-get update -y
                                                                           sudo apt-get install -y terraform

                                                                             else
                                                                                 echo "Unsupported OS: $ID. Please install Terraform manually."
                                                                                     exit 1
                                                                                       fi

                                                                                         echo "Terraform installed: $(terraform version | head -n 1)"
                                                                                         else
                                                                                           echo "Terraform is already installed: $(terraform version | head -n 1)"
                                                                                           fi

                                                                                           # ==========================================
                                                                                           # 2. SELECT TARGET AWS REGION
                                                                                           # ==========================================
                                                                                           echo ""
                                                                                           echo "=========================================="
                                                                                           echo "     Kubeadm Cluster Terraform Deploy     "
                                                                                           echo "=========================================="
                                                                                           read -rp "Enter target AWS Region [us-east-1]: " AWS_REGION
                                                                                           AWS_REGION=${AWS_REGION:-us-east-1}

                                                                                           # ==========================================
                                                                                           # 3. CREATE 'my-key' IN TARGET REGION IF MISSING
                                                                                           # ==========================================
                                                                                           echo ""
                                                                                           echo "Checking for Key Pair '$KEY_NAME' in region '$AWS_REGION'..."
                                                                                           if aws ec2 describe-key-pairs --region "$AWS_REGION" --key-names "$KEY_NAME" &> /dev/null; then
                                                                                             echo "Key Pair '$KEY_NAME' already exists in $AWS_REGION."
                                                                                             else
                                                                                               echo "Creating Key Pair '$KEY_NAME' in $AWS_REGION..."
                                                                                                 aws ec2 create-key-pair \
                                                                                                     --key-name "$KEY_NAME" \
                                                                                                         --region "$AWS_REGION" \
                                                                                                             --query "KeyMaterial" \
                                                                                                                 --output text > "${KEY_NAME}.pem"
                                                                                                                   chmod 400 "${KEY_NAME}.pem"
                                                                                                                     echo "Saved private key to $(pwd)/${KEY_NAME}.pem"
                                                                                                                     fi

                                                                                                                     # ==========================================
                                                                                                                     # 4. INITIALIZE & APPLY TERRAFORM
                                                                                                                     # ==========================================
                                                                                                                     echo ""
                                                                                                                     echo "Initializing Terraform..."
                                                                                                                     terraform init

                                                                                                                     echo ""
                                                                                                                     echo "Deploying infrastructure in $AWS_REGION with key '$KEY_NAME'..."
                                                                                                                     terraform apply -var="aws_region=$AWS_REGION" -var="key_name=$KEY_NAME" -auto-approve
