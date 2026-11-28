# Assumptions, Limitations and Responsible Interpretation

1. **Fictional business:** Maven Market is a learning case, not a verified real company.
2. **Historical period:** The transaction files cover 1997 and 1998. The results are not representative of today's retail market.
3. **Transaction grain:** The documented sales fields do not include a conventional order ID. Each source row is treated as one product sales line / unit proxy. Row counts must not be labelled as unique orders.
4. **Frequency:** RFM frequency counts source sales rows. Repeat-buyer analysis uses distinct purchase dates as a proxy, not distinct basket/order IDs.
5. **Revenue:** Gross revenue is calculated from the product retail price listed in the product dimension. It may not reflect historical discounts or actual transaction-level price paid.
6. **Cost:** Product cost is a product-level value. Gross profit is a calculated estimate using listed price minus listed cost.
7. **Returns:** The return file is separate and does not contain customer ID or original sale ID. Return-adjusted values by product/store are estimates, not exact matched net sales.
8. **Missing data:** Null and unmatched keys must be measured using the audit script. Do not silently replace or remove rows.
9. **RFM scoring:** NTILE(5) creates relative quintile scores within this dataset. Segment thresholds are analytical choices, not universal business standards.
10. **Cohort retention:** A customer counts as retained in a month if at least one sales row appears in that month.
11. **Causality:** Observational differences do not prove that a promotion, membership tier or customer characteristic caused a sales outcome.
12. **Privacy:** Do not publish customer names, addresses, phone numbers or other personal details in screenshots or derived outputs.

Always disclose these assumptions in a portfolio or interview.
