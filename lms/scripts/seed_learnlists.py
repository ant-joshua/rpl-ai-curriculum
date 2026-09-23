import json
import subprocess

learnlists = [
    {
        "id": "ll-cloud-architect",
        "slug": "cloud-architect",
        "title": "Cloud Solutions & Edge Architecture",
        "description": "Master AWS serverless, CloudFront global CDN distribution, and Cloudflare sub-millisecond Edge Workers.",
        "category": "cloud",
        "icon": "cloud",
        "level": "Intermediate",
        "project_slugs": ["aws-s3-cloudfront-cdn", "cf-edge-worker-api", "docker-web-app"],
        "estimated_hours": 12,
        "is_featured": 1
    },
    {
        "id": "ll-ai-engineer",
        "slug": "ai-engineer",
        "title": "Production AI & Autonomous Agents Track",
        "description": "Build production-grade RAG systems, tool-calling multi-agent loops, and robust LLM guardrails.",
        "category": "ai",
        "icon": "bot",
        "level": "Advanced",
        "project_slugs": ["rag-vector-knowledge-base", "autonomous-research-agent", "mastra-ai-agent"],
        "estimated_hours": 16,
        "is_featured": 1
    },
    {
        "id": "ll-cyber-defense",
        "slug": "cyber-defense",
        "title": "Practical Web Threat Defense & SecOps",
        "description": "Protect real-world web apps against OWASP Top 10 vulnerabilities, BOLA/IDOR, and insecure auth flows.",
        "category": "cybersecurity",
        "icon": "shield",
        "level": "Intermediate",
        "project_slugs": ["owasp-threat-defense", "auth-system"],
        "estimated_hours": 10,
        "is_featured": 1
    },
    {
        "id": "ll-devops-sre",
        "slug": "devops-sre",
        "title": "DevOps, SRE & Platform Engineering",
        "description": "Design multi-stage container pipelines, automated CI/CD with GitHub Actions, and Prometheus SRE monitoring.",
        "category": "devops",
        "icon": "terminal",
        "level": "Intermediate",
        "project_slugs": ["docker-github-actions-cicd", "prometheus-sre-monitoring", "docker-web-app"],
        "estimated_hours": 14,
        "is_featured": 1
    },
    {
        "id": "ll-fullstack-systems",
        "slug": "fullstack-systems",
        "title": "Full-Stack Software & Architecture",
        "description": "Build end-to-end applications from component design systems to high-performance REST APIs and real-time state.",
        "category": "software",
        "icon": "code",
        "level": "Beginner",
        "project_slugs": ["portfolio-site", "interactive-quiz", "task-manager-api", "fullstack-blog"],
        "estimated_hours": 20,
        "is_featured": 0
    },
    {
        "id": "ll-data-lakehouse",
        "slug": "data-lakehouse",
        "title": "Data Engineering & Analytics Lakehouse",
        "description": "Process columnar Parquet datasets, build vectorized analytical pipelines with DuckDB, and publish live dashboards.",
        "category": "data",
        "icon": "database",
        "level": "Intermediate",
        "project_slugs": ["duckdb-event-lakehouse", "react-dashboard"],
        "estimated_hours": 12,
        "is_featured": 0
    }
]

sql_statements = ["PRAGMA foreign_keys=OFF;"]
for ll in learnlists:
    project_slugs_json = json.dumps(ll["project_slugs"])
    sql = f"""INSERT OR REPLACE INTO learnlists (id, slug, title, description, category, icon, level, project_slugs, estimated_hours, is_featured)
VALUES ('{ll["id"]}', '{ll["slug"]}', '{ll["title"]}', '{ll["description"]}', '{ll["category"]}', '{ll["icon"]}', '{ll["level"]}', '{project_slugs_json}', {ll["estimated_hours"]}, {ll["is_featured"]});"""
    sql_statements.append(sql)

seed_file = "/home/midory/rpl-ai-curriculum/lms/migrations/seed_learnlists.sql"
with open(seed_file, "w", encoding="utf-8") as f:
    f.write("\n".join(sql_statements))

print("Wrote seed_learnlists.sql. Ready to execute on remote D1.")
