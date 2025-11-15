#!/usr/bin/env python3
"""
Analyse basique des données Orange - Sans dépendances externes
Utilise uniquement les bibliothèques Python standard
"""

import csv
import statistics
from collections import Counter, defaultdict

def load_data(filename):
    """Charge les données CSV"""
    data = []
    with open(filename, 'r', encoding='utf-8') as file:
        reader = csv.DictReader(file)
        for row in reader:
            # Conversion des types
            row['monthly_charges'] = float(row['monthly_charges'])
            row['total_charges'] = float(row['total_charges'])
            row['contract_length'] = int(row['contract_length'])
            row['data_usage_gb'] = float(row['data_usage_gb'])
            row['call_minutes'] = float(row['call_minutes'])
            row['satisfaction_score'] = float(row['satisfaction_score'])
            row['churn'] = int(row['churn'])
            data.append(row)
    return data

def basic_stats(data):
    """Calcule les statistiques de base"""
    print("🚀 ANALYSE ORANGE DATA PIPELINE")
    print("=" * 50)
    
    print(f"\n📊 Dataset: {len(data):,} clients")
    
    # Statistiques churn
    churns = [row['churn'] for row in data]
    churn_rate = sum(churns) / len(churns)
    print(f"📈 Taux de churn: {churn_rate:.1%}")
    
    # Statistiques revenus
    revenues = [row['monthly_charges'] for row in data]
    avg_revenue = statistics.mean(revenues)
    print(f"💰 Revenus moyens: {avg_revenue:.2f}€/mois")
    
    # Satisfaction
    satisfaction = [row['satisfaction_score'] for row in data]
    avg_satisfaction = statistics.mean(satisfaction)
    print(f"😊 Satisfaction moyenne: {avg_satisfaction:.1f}/10")
    
    return churn_rate, avg_revenue, avg_satisfaction

def churn_analysis(data):
    """Analyse du churn par segments"""
    print("\n🎯 ANALYSE DU CHURN PAR SEGMENTS")
    print("-" * 40)
    
    # Churn par durée de contrat
    contract_churn = defaultdict(list)
    for row in data:
        contract_churn[row['contract_length']].append(row['churn'])
    
    print("📋 Churn par durée de contrat:")
    for contract in sorted(contract_churn.keys()):
        churns = contract_churn[contract]
        rate = sum(churns) / len(churns)
        print(f"   • {contract} mois: {rate:.1%} ({sum(churns)}/{len(churns)} clients)")
    
    # Churn par niveau de satisfaction
    satisfaction_segments = {
        'Faible (≤5)': [],
        'Moyen (6-7)': [],
        'Élevé (≥8)': []
    }
    
    for row in data:
        score = row['satisfaction_score']
        churn = row['churn']
        if score <= 5:
            satisfaction_segments['Faible (≤5)'].append(churn)
        elif score <= 7:
            satisfaction_segments['Moyen (6-7)'].append(churn)
        else:
            satisfaction_segments['Élevé (≥8)'].append(churn)
    
    print("\n📊 Churn par niveau de satisfaction:")
    for segment, churns in satisfaction_segments.items():
        if churns:
            rate = sum(churns) / len(churns)
            print(f"   • {segment}: {rate:.1%} ({sum(churns)}/{len(churns)} clients)")

def revenue_analysis(data):
    """Analyse des revenus"""
    print("\n💰 ANALYSE DES REVENUS")
    print("-" * 30)
    
    # Revenus par segment de churn
    retained_revenues = [row['monthly_charges'] for row in data if row['churn'] == 0]
    churned_revenues = [row['monthly_charges'] for row in data if row['churn'] == 1]
    
    print(f"📈 Revenus clients retenus: {statistics.mean(retained_revenues):.2f}€/mois")
    print(f"📉 Revenus clients perdus: {statistics.mean(churned_revenues):.2f}€/mois")
    
    # Impact financier
    total_lost_revenue = sum(churned_revenues)
    annual_lost_revenue = total_lost_revenue * 12
    
    print(f"\n💸 Impact financier du churn:")
    print(f"   • Revenus mensuels perdus: {total_lost_revenue:,.2f}€")
    print(f"   • Estimation annuelle: {annual_lost_revenue:,.2f}€")

def key_insights(data):
    """Insights clés pour l'entretien"""
    print("\n🎯 INSIGHTS CLÉS POUR L'ENTRETIEN ORANGE")
    print("=" * 50)
    
    # Facteurs de risque
    high_risk_clients = []
    for row in data:
        risk_score = 0
        if row['satisfaction_score'] < 6:
            risk_score += 2
        if row['contract_length'] == 12:
            risk_score += 1
        if row['monthly_charges'] > 60:
            risk_score += 1
        
        if risk_score >= 2:
            high_risk_clients.append(row)
    
    high_risk_churn_rate = sum(row['churn'] for row in high_risk_clients) / len(high_risk_clients) if high_risk_clients else 0
    
    print(f"🚨 Clients à haut risque identifiés: {len(high_risk_clients)}")
    print(f"📊 Taux de churn haut risque: {high_risk_churn_rate:.1%}")
    
    # ROI estimation
    retention_cost_per_client = 30  # €
    avg_clv = statistics.mean([row['monthly_charges'] for row in data]) * 24  # 24 mois
    
    potential_saves = len(high_risk_clients) * 0.5  # 50% de rétention
    revenue_saved = potential_saves * avg_clv
    investment = len(high_risk_clients) * retention_cost_per_client
    roi = ((revenue_saved - investment) / investment * 100) if investment > 0 else 0
    
    print(f"\n💡 POTENTIEL D'AMÉLIORATION:")
    print(f"   • Clients sauvables: {potential_saves:.0f}")
    print(f"   • Revenus sauvés: {revenue_saved:,.2f}€")
    print(f"   • Investissement: {investment:,.2f}€")
    print(f"   • ROI estimé: {roi:.0f}%")
    
    print(f"\n🚀 RECOMMANDATIONS:")
    print(f"   1. Focus satisfaction client (facteur #1)")
    print(f"   2. Inciter contrats longs (24-36 mois)")
    print(f"   3. Programme rétention ciblé")
    print(f"   4. Monitoring prédictif temps réel")

def main():
    try:
        # Chargement des données
        data = load_data('data/telecom_data.csv')
        
        # Analyses
        basic_stats(data)
        churn_analysis(data)
        revenue_analysis(data)
        key_insights(data)
        
        print(f"\n✅ ANALYSE TERMINÉE - PRÊT POUR L'ENTRETIEN ORANGE!")
        print(f"📋 Pipeline complète: Données → AWS → ML → Insights")
        
    except FileNotFoundError:
        print("❌ Fichier data/telecom_data.csv non trouvé")
        print("Assurez-vous d'être dans le bon répertoire")
    except Exception as e:
        print(f"❌ Erreur: {e}")

if __name__ == "__main__":
    main()
