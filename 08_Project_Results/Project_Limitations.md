# Project Limitations

- The dataset is historical and represents marketplace activity during approximately 2016–2018.
- Missing order timestamps and product attributes limit some calculations and classifications.
- Review text fields are frequently missing; review-score analysis therefore provides more coverage than qualitative comment analysis.
- Geolocation contains duplicate records and repeated ZIP prefixes, requiring careful interpretation.
- Repeat-purchase and RFM results are constrained by the available observation period and eligibility rules.
- Product-item sales and payment transaction value are different measures; neither should be labelled profit.
- Power BI uses Import mode, so source database changes require a model refresh.
- Dashboard KPIs can differ when date filters, populations or denominators differ.
- The project is descriptive and diagnostic; observed associations do not establish causation.
- Predictive modelling and machine-learning deployment are outside the completed project scope.
