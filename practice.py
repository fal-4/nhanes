import statsmodels.api as sm
import pandas as pd
import matplotlib.pyplot as plt
import numpy as np
import sqlite3
import statsmodels.stats.diagnostic as sms
from sklearn.preprocessing import StandardScaler
import os
def make_categorical(df):
    bins = [0,1,2,4,float('inf')]
    labels = ['Below Poverty','Near Poverty','Middle Income','Higher Income']
    df['income_group'] = pd.cut(df['income_ratio'],bins = bins, labels = labels)
    food_labels = {1.0: 'Often Worried', 2.0: 'Sometimes Worried', 3.0: 'Never Worried'}
    df['food_worry_label'] = df['food_worry'].map(food_labels)
    return df
def clean_data(df):
    df_dropna = df.dropna(subset = ['food_worry','income_ratio','phq9_score'])
    scaler = StandardScaler()
    #print(f"Number removed rows with phq9:  {df['phq9_score'].count() - df_dropna['phq9_score'].count()}" )# check if these numbers are too large
    x = df_dropna[['food_worry','income_ratio']]
    x = scaler.fit_transform(x)
    y = df_dropna[['phq9_score']]
    x = sm.add_constant(x)
    return x,y
def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    data_path = os.path.join(script_dir,'data/nhanes.db')
    print(data_path)
    conn = sqlite3.connect(data_path)
    df = pd.read_sql("SELECT * FROM nhanes_combined", conn)
    #print(df.describe())
    df = make_categorical(df)
    #print(df['income_group'].head(10))
    x,y= clean_data(df)

    #now trying OLS linear regression
    model = sm.OLS(y,x).fit()
    #check performance and assumptions
    print("STANDARD OLS")
    print(model.summary())
    names = ['Lagrange multiplier statistic', 'p-value', 'f-value', 'f p-value']
    test = sms.het_breuschpagan(model.resid, model.model.exog)
    for name, value in zip(names, test):
        print(f"{name}: {value:.4f}")
    print(".....................................................................")
    import sys; sys.stdout.flush()
    #heteroskedasticity violated, so use robust SE
    print("ROBUST OLS")
    model_robust = sm.OLS(y,x).fit(cov_type= 'HC3')
    print(str(model_robust.summary()) )
main()

