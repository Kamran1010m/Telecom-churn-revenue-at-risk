* Encoding: UTF-8.
* 1. Value labels for coded variables (UCI documentation).
VALUE LABELS
  Complains 0 'No complaint' 1 'Complained'
  /Churn 0 'Stayed' 1 'Churned'
  /TariffPlan 1 'Pay as you go' 2 'Contractual'
  /Status 1 'Active' 2 'Non-active'.
VARIABLE LEVEL Complains Churn TariffPlan Status AgeGroup (NOMINAL).

* 2. Chi-square test: is churn associated with complaints?.
CROSSTABS
  /TABLES=Complains BY Churn
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT ROW.


* 3. Independent-samples t-test: usage and value, churned vs stayed.
T-TEST GROUPS=Churn(0 1)
  /VARIABLES=SubscriptionLength SecondsofUse Frequencyofuse FrequencyofSMS CustomerValue
  /CRITERIA=CI(.95).


* 4. Binary logistic regression: drivers of churn.
LOGISTIC REGRESSION VARIABLES Churn
  /METHOD=ENTER Complains Status TariffPlan CallFailure SubscriptionLength Frequencyofuse FrequencyofSMS
  /CATEGORICAL=Status TariffPlan
  /CONTRAST (Status)=Indicator(1)
  /CONTRAST (TariffPlan)=Indicator(1)
  /PRINT=CI(95)
  /CRITERIA=PIN(.05) POUT(.10) ITERATE(20) CUT(.5).
