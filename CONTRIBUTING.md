# Contributing Guidelines

Thank you for your interest in **Student Mental Health Analysis Using MySQL**!

## 1. Repository Conventions
- **Preserve Raw Data:** Never modify `dataset/original_dataset.csv`.
- **Preserve Core SQL Order:** Keep `sql/01`–`13` deterministic, `ONLY_FULL_GROUP_BY` compliant, and reproducible on MySQL 8.0+.
- **No Unverified Claims:** Only document query outputs, `EXPLAIN` plans, and metrics actually observed from MySQL execution.
- **No Secrets:** Never commit `.env`, `node_modules/`, virtual environments, or database dumps.

## 2. Submitting Changes
1. Fork the repository and create a feature branch (`git checkout -b feature/your-change`).
2. Test SQL changes against a local `student_mental_health_db` instance on MySQL 8.0+.
3. Run `git status` before committing to confirm no `.env` or build artifacts are staged.
4. Open a Pull Request describing what was tested and observed.
