#!/usr/bin/env python3
"""
Générateur de données synthétiques pour la pipeline Orange
Simule des données de télécommunications réalistes
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random

def generate_telecom_data(n_customers=5000):
    """
    Génère un dataset synthétique de données télécom
    
    Args:
        n_customers (int): Nombre de clients à générer
    
    Returns:
        pd.DataFrame: Dataset avec colonnes télécom
    """
    
    # Seed pour reproductibilité
    np.random.seed(42)
    random.seed(42)
    
    # Génération des IDs clients
    customer_ids = [f"CUST_{str(i).zfill(6)}" for i in range(1, n_customers + 1)]
    
    # Génération des données avec corrélations réalistes
    data = []
    
    for customer_id in customer_ids:
        # Profil client de base
        contract_length = np.random.choice([12, 24, 36], p=[0.4, 0.4, 0.2])
        
        # Charges mensuelles (corrélées avec durée contrat)
        base_monthly = 25 + (contract_length / 12) * 15
        monthly_charges = np.random.normal(base_monthly, 8)
        monthly_charges = max(15, min(80, monthly_charges))  # Bornes réalistes
        
        # Charges totales (basées sur ancienneté simulée)
        months_active = np.random.randint(1, contract_length + 24)
        total_charges = monthly_charges * months_active + np.random.normal(0, 50)
        total_charges = max(monthly_charges, total_charges)
        
        # Usage data (corrélé avec charges)
        data_usage_gb = np.random.exponential(scale=monthly_charges/3)
        data_usage_gb = min(100, data_usage_gb)  # Cap à 100GB
        
        # Minutes d'appel (inversement corrélé avec data usage - profils différents)
        call_minutes = np.random.normal(300 - data_usage_gb*2, 100)
        call_minutes = max(0, call_minutes)
        
        # Score de satisfaction (influencé par le ratio qualité/prix)
        value_ratio = monthly_charges / (data_usage_gb + call_minutes/60 + 1)
        satisfaction_base = 8 - (value_ratio - 1) * 2
        satisfaction_score = np.random.normal(satisfaction_base, 1.5)
        satisfaction_score = max(1, min(10, satisfaction_score))
        
        # Churn (fortement corrélé avec satisfaction et contrat court)
        churn_prob = 0.1  # Base 10%
        if satisfaction_score < 5:
            churn_prob += 0.4
        elif satisfaction_score < 7:
            churn_prob += 0.2
        
        if contract_length == 12:
            churn_prob += 0.15
        elif contract_length == 24:
            churn_prob += 0.05
            
        # Clients avec forte consommation mais insatisfaits = très à risque
        if data_usage_gb > 50 and satisfaction_score < 6:
            churn_prob += 0.3
            
        churn = 1 if np.random.random() < churn_prob else 0
        
        data.append({
            'customer_id': customer_id,
            'monthly_charges': round(monthly_charges, 2),
            'total_charges': round(total_charges, 2),
            'contract_length': contract_length,
            'data_usage_gb': round(data_usage_gb, 1),
            'call_minutes': round(call_minutes, 0),
            'satisfaction_score': round(satisfaction_score, 1),
            'churn': churn
        })
    
    df = pd.DataFrame(data)
    
    # Ajout de quelques valeurs manquantes réalistes (2-3%)
    missing_indices = np.random.choice(df.index, size=int(len(df) * 0.02), replace=False)
    df.loc[missing_indices, 'total_charges'] = np.nan
    
    return df

def save_dataset(df, filepath):
    """Sauvegarde le dataset avec métadonnées"""
    df.to_csv(filepath, index=False)
    
    # Statistiques de génération
    stats = {
        'generated_at': datetime.now().isoformat(),
        'n_customers': len(df),
        'churn_rate': df['churn'].mean(),
        'avg_satisfaction': df['satisfaction_score'].mean(),
        'missing_values': df.isnull().sum().sum()
    }
    
    print("📊 Dataset généré avec succès!")
    print(f"   • Clients: {stats['n_customers']:,}")
    print(f"   • Taux de churn: {stats['churn_rate']:.1%}")
    print(f"   • Satisfaction moyenne: {stats['avg_satisfaction']:.1f}/10")
    print(f"   • Valeurs manquantes: {stats['missing_values']}")
    print(f"   • Fichier: {filepath}")
    
    return stats

if __name__ == "__main__":
    # Génération du dataset
    df = generate_telecom_data(n_customers=5000)
    
    # Sauvegarde
    import os
    os.makedirs('../data', exist_ok=True)
    stats = save_dataset(df, '../data/telecom_data.csv')
    
    # Aperçu des données
    print("\n📋 Aperçu des données:")
    print(df.head())
    print(f"\n📈 Forme du dataset: {df.shape}")
    print(f"\n🔍 Types de données:")
    print(df.dtypes)
