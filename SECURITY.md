# Security Policy & Data Privacy Guidelines

## 1. Credential & Environment Protection
- **Never commit `.env` files** or local MySQL configuration files (`my.ini`, `*.cnf`). Only `.env.example` templates with placeholder values are tracked in Git.
- **No `root` credentials in apps:** Application layers (`student-mental-health-dashboard/backend` and `phase_6_powerbi/app.py`) must connect using a least-privilege MySQL user granted only `SELECT ON student_mental_health_db.*`.
- **TLS/SSL in Cloud:** Local development uses `127.0.0.1` (`allowPublicKeyRetrieval` for `caching_sha2_password` on localhost only); any cloud deployment must enforce TLS/SSL.

## 2. Dataset Privacy & Ethical Use
- `dataset/original_dataset.csv` is an anonymized public Kaggle survey (`n = 101` rows) containing no names, emails, or government IDs.
- Dashboard views and APIs do **not** expose `student_id` or individual identifiable records in public charts.
- All outputs represent **descriptive survey associations only**—never clinical diagnoses or causal claims.

## 3. Reporting Security Issues
If you discover an accidentally exposed credential or vulnerability in this repository, please open a GitHub issue (without posting secrets) or contact the repository owner directly.
