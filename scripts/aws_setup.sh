#!/bin/bash
# 🚀 Script de Configuration AWS - Pipeline Orange
# Automatise la création de l'infrastructure AWS pour la pipeline Data

set -e  # Arrêt en cas d'erreur

echo "🚀 Démarrage de la configuration AWS Pipeline Orange..."

# Variables de configuration
BUCKET_NAME="orange-data-pipeline-demo"
DATABASE_NAME="orange_telecom_db"
CRAWLER_NAME="orange-telecom-crawler"
ROLE_NAME="GlueServiceRole"
REGION="eu-west-1"  # Paris region pour Orange

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Vérification des prérequis
check_prerequisites() {
    print_status "Vérification des prérequis..."
    
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI n'est pas installé. Installez-le d'abord."
        exit 1
    fi
    
    if ! aws sts get-caller-identity &> /dev/null; then
        print_error "AWS CLI n'est pas configuré. Exécutez 'aws configure' d'abord."
        exit 1
    fi
    
    print_success "Prérequis validés"
}

# Création du bucket S3
create_s3_bucket() {
    print_status "Création du bucket S3: $BUCKET_NAME"
    
    if aws s3 ls "s3://$BUCKET_NAME" 2>&1 | grep -q 'NoSuchBucket'; then
        aws s3 mb "s3://$BUCKET_NAME" --region $REGION
        print_success "Bucket S3 créé: $BUCKET_NAME"
    else
        print_warning "Bucket S3 existe déjà: $BUCKET_NAME"
    fi
    
    # Configuration du bucket
    aws s3api put-bucket-versioning \
        --bucket $BUCKET_NAME \
        --versioning-configuration Status=Enabled
    
    print_success "Versioning activé sur le bucket"
}

# Upload des données
upload_data() {
    print_status "Upload du dataset vers S3..."
    
    if [ -f "../data/telecom_data.csv" ]; then
        aws s3 cp ../data/telecom_data.csv "s3://$BUCKET_NAME/raw-data/telecom_data.csv"
        print_success "Dataset uploadé vers S3"
    else
        print_error "Fichier ../data/telecom_data.csv non trouvé"
        exit 1
    fi
}

# Création de la base de données Glue
create_glue_database() {
    print_status "Création de la base de données Glue: $DATABASE_NAME"
    
    aws glue create-database \
        --database-input Name=$DATABASE_NAME,Description="Base de données pour l'analyse télécom Orange" \
        2>/dev/null || print_warning "Base de données existe déjà"
    
    print_success "Base de données Glue configurée"
}

# Création du rôle IAM pour Glue (si nécessaire)
create_glue_role() {
    print_status "Vérification du rôle IAM Glue..."
    
    ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
    ROLE_ARN="arn:aws:iam::$ACCOUNT_ID:role/$ROLE_NAME"
    
    if ! aws iam get-role --role-name $ROLE_NAME &> /dev/null; then
        print_status "Création du rôle IAM Glue..."
        
        # Trust policy pour Glue
        cat > trust-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "glue.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

        aws iam create-role \
            --role-name $ROLE_NAME \
            --assume-role-policy-document file://trust-policy.json
        
        # Attacher les policies nécessaires
        aws iam attach-role-policy \
            --role-name $ROLE_NAME \
            --policy-arn arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole
        
        aws iam attach-role-policy \
            --role-name $ROLE_NAME \
            --policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess
        
        rm trust-policy.json
        print_success "Rôle IAM Glue créé"
        
        # Attendre que le rôle soit propagé
        sleep 10
    else
        print_warning "Rôle IAM existe déjà"
    fi
    
    echo $ROLE_ARN
}

# Création du Glue Crawler
create_glue_crawler() {
    local role_arn=$1
    print_status "Création du Glue Crawler: $CRAWLER_NAME"
    
    aws glue create-crawler \
        --name $CRAWLER_NAME \
        --role $role_arn \
        --database-name $DATABASE_NAME \
        --description "Crawler pour analyser les données télécom Orange" \
        --targets "S3Targets=[{Path=s3://$BUCKET_NAME/raw-data/}]" \
        --schema-change-policy "UpdateBehavior=UPDATE_IN_DATABASE,DeleteBehavior=LOG" \
        2>/dev/null || print_warning "Crawler existe déjà"
    
    print_success "Glue Crawler configuré"
}

# Lancement du crawler
run_crawler() {
    print_status "Lancement du Glue Crawler..."
    
    aws glue start-crawler --name $CRAWLER_NAME
    print_success "Crawler lancé - Découverte du schéma en cours..."
    
    print_status "Attente de la fin du crawler (peut prendre 2-3 minutes)..."
    
    # Attendre que le crawler termine
    while true; do
        STATUS=$(aws glue get-crawler --name $CRAWLER_NAME --query 'Crawler.State' --output text)
        if [ "$STATUS" = "READY" ]; then
            break
        fi
        echo "Status: $STATUS - Attente..."
        sleep 10
    done
    
    print_success "Crawler terminé - Schéma découvert"
}

# Vérification de la table créée
verify_table() {
    print_status "Vérification de la table créée..."
    
    TABLES=$(aws glue get-tables --database-name $DATABASE_NAME --query 'TableList[].Name' --output text)
    
    if [ -n "$TABLES" ]; then
        print_success "Tables créées: $TABLES"
        
        # Afficher le schéma
        aws glue get-table --database-name $DATABASE_NAME --name telecom_data \
            --query 'Table.StorageDescriptor.Columns[].{Name:Name,Type:Type}' \
            --output table
    else
        print_error "Aucune table créée"
    fi
}

# Génération des commandes Athena
generate_athena_commands() {
    print_status "Génération des commandes Athena..."
    
    cat > athena_commands.sql << EOF
-- 🔍 Commandes Athena pour tester la pipeline

-- 1. Vérifier la table
DESCRIBE orange_telecom_db.telecom_data;

-- 2. Compter les enregistrements
SELECT COUNT(*) as total_records 
FROM orange_telecom_db.telecom_data;

-- 3. Aperçu des données
SELECT * 
FROM orange_telecom_db.telecom_data 
LIMIT 10;

-- 4. Statistiques de base
SELECT 
    COUNT(*) as total_customers,
    AVG(monthly_charges) as avg_monthly_charges,
    AVG(satisfaction_score) as avg_satisfaction,
    SUM(churn) as total_churns,
    AVG(churn) * 100 as churn_rate_percent
FROM orange_telecom_db.telecom_data;
EOF

    print_success "Commandes Athena générées dans athena_commands.sql"
}

# Affichage du résumé
display_summary() {
    print_success "🎉 Configuration AWS terminée avec succès!"
    echo ""
    echo "📊 Ressources créées:"
    echo "   • Bucket S3: s3://$BUCKET_NAME"
    echo "   • Base Glue: $DATABASE_NAME"
    echo "   • Crawler: $CRAWLER_NAME"
    echo "   • Table: telecom_data"
    echo ""
    echo "🔍 Prochaines étapes:"
    echo "   1. Ouvrir la console Athena AWS"
    echo "   2. Exécuter les requêtes dans athena_commands.sql"
    echo "   3. Lancer le notebook Jupyter: analysis/telecom_analysis.ipynb"
    echo ""
    echo "💡 Commandes utiles:"
    echo "   aws s3 ls s3://$BUCKET_NAME --recursive"
    echo "   aws glue get-crawler --name $CRAWLER_NAME"
    echo "   aws athena start-query-execution --query-string \"SELECT COUNT(*) FROM $DATABASE_NAME.telecom_data\""
}

# Fonction principale
main() {
    echo "🚀 AWS Data Pipeline Setup - Orange Interview Project"
    echo "=================================================="
    
    check_prerequisites
    create_s3_bucket
    upload_data
    create_glue_database
    
    ROLE_ARN=$(create_glue_role)
    create_glue_crawler $ROLE_ARN
    run_crawler
    verify_table
    generate_athena_commands
    
    display_summary
}

# Gestion des erreurs
trap 'print_error "Script interrompu"; exit 1' INT

# Exécution
main "$@"
