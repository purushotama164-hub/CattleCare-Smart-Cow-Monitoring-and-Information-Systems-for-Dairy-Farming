from app.database import engine
from sqlalchemy import inspect, text

insp = inspect(engine)
tables = insp.get_table_names()
print("=================================================================")
print("             CATTLECARE DATABASE SCHEMA (POSTGRESQL)")
print("=================================================================\n")

with engine.connect() as conn:
    for t in sorted(tables):
        if t == "alembic_version":
            continue
        row_count = conn.execute(text(f"SELECT COUNT(*) FROM {t}")).scalar()
        pks = insp.get_pk_constraint(t)['constrained_columns']
        cols = insp.get_columns(t)
        fks = insp.get_foreign_keys(t)
        indexes = insp.get_indexes(t)

        print(f"TABLE: {t.upper()} (Total Rows: {row_count})")
        print(f"  Primary Key: {', '.join(pks)}")
        print("  Columns:")
        for c in cols:
            nullable = "NULL" if c['nullable'] else "NOT NULL"
            default = f" DEFAULT {c['default']}" if c.get('default') else ""
            print(f"    - {c['name']:<24} {str(c['type']):<20} {nullable:<10} {default}")
        if fks:
            print("  Foreign Keys:")
            for fk in fks:
                print(f"    - {', '.join(fk['constrained_columns'])} -> {fk['referred_table']}.{', '.join(fk['referred_columns'])}")
        if indexes:
            print("  Indexes:")
            for idx in indexes:
                unique = "UNIQUE " if idx.get('unique') else ""
                print(f"    - {unique}{idx['name']} on ({', '.join(idx['column_names'])})")
        print("-" * 65 + "\n")
