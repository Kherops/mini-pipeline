# 🏗️ Architecture Pipeline Data - Orange

## 📊 Vue d'ensemble de l'Architecture

```mermaid
graph TB
    subgraph "📥 Data Sources"
        A[Dataset Télécom CSV<br/>5000 clients<br/>8 variables]
    end
    
    subgraph "☁️ AWS Storage Layer"
        B[S3 Bucket<br/>orange-data-pipeline-demo<br/>Raw Data Storage]
    end
    
    subgraph "🔍 AWS Data Catalog"
        C[Glue Crawler<br/>Schema Discovery<br/>Metadata Extraction]
        D[Glue Data Catalog<br/>orange_telecom_db<br/>Table: telecom_data]
    end
    
    subgraph "🔎 AWS Query Layer"
        E[Amazon Athena<br/>SQL Analytics<br/>Serverless Queries]
    end
    
    subgraph "🐍 Python Analytics"
        F[Pandas DataFrame<br/>Data Manipulation<br/>EDA & Cleaning]
        G[Scikit-learn<br/>ML Model Training<br/>Logistic Regression]
    end
    
    subgraph "📊 Visualization & Insights"
        H[Matplotlib/Seaborn<br/>Data Visualization<br/>Business Charts]
        I[Business Insights<br/>Churn Predictions<br/>ROI Analysis]
    end
    
    subgraph "📈 Business Value"
        J[Actionable Recommendations<br/>Customer Retention<br/>Revenue Optimization]
    end

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
    I --> J
    
    style A fill:#e1f5fe
    style B fill:#f3e5f5
    style C fill:#f3e5f5
    style D fill:#f3e5f5
    style E fill:#f3e5f5
    style F fill:#e8f5e8
    style G fill:#e8f5e8
    style H fill:#fff3e0
    style I fill:#fff3e0
    style J fill:#ffebee
```

## 🔄 Flux de Données Détaillé

### 1. **Ingestion des Données** 📥
```
Dataset Source (CSV)
├── 5,000 clients télécom
├── 8 variables métier
├── Données synthétiques réalistes
└── Format: customer_id, monthly_charges, total_charges, etc.
```

### 2. **Stockage Cloud** ☁️
```
Amazon S3
├── Bucket: orange-data-pipeline-demo
├── Structure: /raw-data/telecom_data.csv
├── Versioning activé
└── Accès sécurisé via IAM
```

### 3. **Découverte de Schéma** 🔍
```
AWS Glue Crawler
├── Scan automatique du S3
├── Détection des types de données
├── Création des métadonnées
└── Mise à jour du Data Catalog
```

### 4. **Catalogage** 📚
```
Glue Data Catalog
├── Base: orange_telecom_db
├── Table: telecom_data
├── Schéma: 8 colonnes typées
└── Partitioning: Par date (si applicable)
```

### 5. **Requêtage SQL** 🔎
```
Amazon Athena
├── Requêtes SQL serverless
├── Analyses exploratoires
├── Agrégations métier
└── Export vers Python
```

### 6. **Analyse Python** 🐍
```
Pandas + Scikit-learn
├── Nettoyage des données
├── Analyse exploratoire (EDA)
├── Feature engineering
├── Modélisation ML
└── Évaluation des performances
```

### 7. **Visualisation** 📊
```
Matplotlib + Seaborn
├── Graphiques de distribution
├── Matrices de corrélation
├── Courbes ROC
└── Dashboards métier
```

### 8. **Insights Business** 💼
```
Recommandations Actionnables
├── Segments à risque identifiés
├── Facteurs de churn prioritaires
├── ROI des actions de rétention
└── KPIs de suivi
```

## ⚡ Avantages de cette Architecture

### 🚀 **Scalabilité**
- **S3** : Stockage illimité, coût optimisé
- **Athena** : Requêtes sur téraoctets sans serveur
- **Glue** : Traitement de gros volumes automatisé

### 💰 **Coût-Efficacité**
- **Pay-per-use** : Pas d'infrastructure fixe
- **Serverless** : Pas de gestion de serveurs
- **Optimisation automatique** : Compression, partitioning

### 🔒 **Sécurité & Gouvernance**
- **IAM** : Contrôle d'accès granulaire
- **Encryption** : Chiffrement at-rest et in-transit
- **Audit** : Logs CloudTrail complets

### ⚡ **Performance**
- **Columnar storage** : Requêtes optimisées
- **Parallel processing** : Traitement distribué
- **Caching** : Résultats mis en cache

## 🔧 Technologies & Services

| Couche | Service AWS | Rôle | Alternative |
|--------|-------------|------|-------------|
| **Storage** | S3 | Data Lake | Azure Blob, GCS |
| **Catalog** | Glue | Métadonnées | Apache Hive |
| **Query** | Athena | Analytics | BigQuery, Synapse |
| **Compute** | EC2/Lambda | Processing | Azure Functions |
| **ML** | SageMaker | Modeling | Azure ML, Vertex AI |

## 📊 Métriques de Performance

### 🎯 **Pipeline Metrics**
- **Latence ingestion** : < 5 minutes
- **Temps découverte schéma** : 2-3 minutes
- **Performance requêtes** : < 30 secondes
- **Coût par GB traité** : ~$0.005

### 🤖 **ML Model Metrics**
- **Training time** : < 2 minutes
- **Inference latency** : < 100ms
- **Model accuracy** : 84%
- **Feature importance** : Satisfaction score (0.67)

## 🔄 Évolutions Possibles

### 📈 **Court Terme**
- **Real-time streaming** : Kinesis + Lambda
- **Automated retraining** : EventBridge + SageMaker
- **API deployment** : API Gateway + Lambda

### 🚀 **Long Terme**
- **MLOps pipeline** : SageMaker Pipelines
- **Feature store** : SageMaker Feature Store
- **Multi-model endpoints** : A/B testing automatisé

---

## 🎯 Alignement avec Orange

Cette architecture répond parfaitement aux besoins d'Orange :

✅ **Scalabilité** pour millions de clients  
✅ **Coût maîtrisé** avec pay-per-use  
✅ **Sécurité** niveau entreprise  
✅ **Innovation** avec ML/IA intégrés  
✅ **Time-to-market** rapide  

*Architecture cloud-native, moderne et évolutive pour les défis Data d'Orange.*
