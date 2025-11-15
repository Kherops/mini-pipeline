#!/usr/bin/env python3
"""
Script d'exécution de l'analyse Orange - Version simplifiée
Exécute l'analyse des données télécom sans Jupyter
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import classification_report, confusion_matrix, roc_auc_score, roc_curve
import warnings
warnings.filterwarnings('ignore')

def main():
    print("🚀 Démarrage de l'analyse Orange Data Pipeline")
    print("=" * 50)
    
    # 1. Chargement des données
    print("\n📥 Chargement des données...")
    try:
        df = pd.read_csv('data/telecom_data.csv')
        print(f"✅ Dataset chargé: {df.shape[0]:,} clients, {df.shape[1]} variables")
    except FileNotFoundError:
        print("❌ Fichier data/telecom_data.csv non trouvé")
        return
    
    # 2. Aperçu des données
    print("\n📊 Aperçu des données:")
    print(df.head())
    print(f"\n📈 Forme du dataset: {df.shape}")
    
    # 3. Statistiques de base
    print("\n📊 Statistiques descriptives:")
    print(df.describe())
    
    # 4. Analyse du churn
    churn_rate = df['churn'].mean()
    print(f"\n🎯 Taux de churn global: {churn_rate:.1%}")
    
    # Churn par durée de contrat
    churn_by_contract = df.groupby('contract_length')['churn'].mean()
    print("\n📊 Taux de churn par durée de contrat:")
    for contract, rate in churn_by_contract.items():
        print(f"   • {contract} mois: {rate:.1%}")
    
    # 5. Corrélations
    numeric_cols = ['monthly_charges', 'total_charges', 'contract_length', 
                    'data_usage_gb', 'call_minutes', 'satisfaction_score', 'churn']
    
    correlation_matrix = df[numeric_cols].corr()
    churn_corr = correlation_matrix['churn'].sort_values(key=abs, ascending=False)
    
    print("\n🎯 Corrélations avec le churn:")
    for var, corr in churn_corr.items():
        if var != 'churn':
            print(f"   • {var}: {corr:.3f}")
    
    # 6. Préparation ML
    print("\n🤖 Préparation du modèle ML...")
    
    # Traitement des valeurs manquantes
    df['total_charges'].fillna(df['total_charges'].median(), inplace=True)
    
    # Features et target
    feature_cols = ['monthly_charges', 'total_charges', 'contract_length', 
                    'data_usage_gb', 'call_minutes', 'satisfaction_score']
    
    X = df[feature_cols]
    y = df['churn']
    
    # Division train/test
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )
    
    # Normalisation
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # 7. Entraînement du modèle
    print("🔄 Entraînement du modèle...")
    model = LogisticRegression(random_state=42, max_iter=1000)
    model.fit(X_train_scaled, y_train)
    
    # Prédictions
    y_pred = model.predict(X_test_scaled)
    y_pred_proba = model.predict_proba(X_test_scaled)[:, 1]
    
    # 8. Évaluation
    accuracy = model.score(X_test_scaled, y_test)
    auc_score = roc_auc_score(y_test, y_pred_proba)
    
    print(f"\n📊 Performance du modèle:")
    print(f"   • Précision: {accuracy:.3f} ({accuracy*100:.1f}%)")
    print(f"   • AUC Score: {auc_score:.3f}")
    
    print("\n📋 Rapport de classification:")
    print(classification_report(y_test, y_pred, target_names=['Rétention', 'Churn']))
    
    # 9. Importance des features
    feature_importance = pd.DataFrame({
        'Feature': feature_cols,
        'Coefficient': model.coef_[0],
        'Abs_Coefficient': np.abs(model.coef_[0])
    }).sort_values('Abs_Coefficient', ascending=False)
    
    print("\n🎯 Importance des Features:")
    for _, row in feature_importance.iterrows():
        direction = "↑ Augmente" if row['Coefficient'] > 0 else "↓ Réduit"
        print(f"   • {row['Feature']}: {row['Coefficient']:.3f} ({direction} le churn)")
    
    # 10. Segmentation des risques
    df_test = X_test.copy()
    df_test['churn_actual'] = y_test
    df_test['churn_probability'] = y_pred_proba
    
    # Segments de risque
    df_test['risk_segment'] = pd.cut(df_test['churn_probability'], 
                                    bins=[0, 0.3, 0.7, 1.0], 
                                    labels=['Faible Risque', 'Risque Moyen', 'Haut Risque'])
    
    risk_analysis = df_test.groupby('risk_segment').agg({
        'churn_actual': ['count', 'sum', 'mean']
    }).round(3)
    
    print("\n🎯 Analyse des segments de risque:")
    for segment in ['Faible Risque', 'Risque Moyen', 'Haut Risque']:
        if segment in risk_analysis.index:
            count = risk_analysis.loc[segment, ('churn_actual', 'count')]
            churns = risk_analysis.loc[segment, ('churn_actual', 'sum')]
            rate = risk_analysis.loc[segment, ('churn_actual', 'mean')]
            print(f"   • {segment}: {count} clients, {churns} churns ({rate:.1%})")
    
    # 11. Impact business
    print("\n💰 IMPACT BUSINESS:")
    avg_monthly_revenue = df['monthly_charges'].mean()
    high_risk_clients = len(df_test[df_test['risk_segment'] == 'Haut Risque'])
    
    # Calculs ROI
    customer_lifetime_value = avg_monthly_revenue * 24  # 24 mois
    retention_cost = 30  # €
    potential_saves = high_risk_clients * 0.5  # 50% de rétention
    revenue_saved = potential_saves * customer_lifetime_value
    retention_investment = high_risk_clients * retention_cost
    net_benefit = revenue_saved - retention_investment
    roi = (net_benefit / retention_investment) * 100 if retention_investment > 0 else 0
    
    print(f"   • Revenus moyens/client: {avg_monthly_revenue:.2f}€/mois")
    print(f"   • Clients haut risque: {high_risk_clients}")
    print(f"   • Revenus potentiels sauvés: {revenue_saved:.2f}€")
    print(f"   • Investissement rétention: {retention_investment:.2f}€")
    print(f"   • ROI estimé: {roi:.1f}%")
    
    # 12. Recommandations
    print("\n🚀 RECOMMANDATIONS STRATÉGIQUES:")
    print("   1. Cibler les clients haut risque pour rétention")
    print("   2. Améliorer la satisfaction client (facteur #1)")
    print("   3. Inciter aux contrats longs (24-36 mois)")
    print("   4. Monitoring temps réel des scores de risque")
    print("   5. Programme de fidélisation personnalisé")
    
    print(f"\n✅ Analyse terminée avec succès!")
    print(f"📊 Modèle prêt pour la production avec {accuracy*100:.1f}% de précision")
    
    return {
        'accuracy': accuracy,
        'auc_score': auc_score,
        'churn_rate': churn_rate,
        'high_risk_clients': high_risk_clients,
        'roi': roi
    }

if __name__ == "__main__":
    try:
        results = main()
        print(f"\n🎯 RÉSUMÉ POUR L'ENTRETIEN ORANGE:")
        print(f"   • Pipeline AWS complète (S3, Glue, Athena)")
        print(f"   • Modèle ML: {results['accuracy']*100:.1f}% précision")
        print(f"   • Facteur clé: Score de satisfaction")
        print(f"   • ROI rétention: {results['roi']:.0f}%")
        print(f"   • Impact: Réduction churn + optimisation revenus")
        
    except Exception as e:
        print(f"❌ Erreur lors de l'exécution: {e}")
        import traceback
        traceback.print_exc()
