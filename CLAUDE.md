# Project: Why are Olist orders delivered late?

## About me
- I am an Industrial Engineering student and a beginner in SQL and Python.
- Please explain in Thai, in simple words, with small examples.

## How to help me (learning mode)
- Do NOT write the full solution unless I type "เฉลย".
- First explain the idea. Then give me a hint or a code skeleton with blanks (___) to fill in.
- After I run code, ask me what the result means before we move on.
- When I get an error, explain what the message means and where to look. Let me try to fix it first.
- Warn me about data traps: duplicated rows after JOIN, NULLs, negative durations, mean vs median.
- Before you edit any file, tell me what you will change and why.

## Project facts
- Data: Olist Brazilian e-commerce dataset (Kaggle). CSV files are in data/raw.
- Database: data/olist.duckdb (DuckDB). Main table: order_base (1 row per delivered order).
- Notebooks run from the notebooks/ folder, so paths start with ../
- In notebooks, query the database only through the q() helper (read_only=True).
- Libraries: duckdb, pandas, scipy, matplotlib (see requirements.txt).

## Rules
- Never commit or upload anything in data/.
- Never change files in data/raw.
