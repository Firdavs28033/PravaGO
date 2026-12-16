"""audit_event is append-only: UPDATE and DELETE are rejected
(docs/SECURITY.md §11). TRUNCATE is not blocked here because the test
runner flushes tables with it; in staging/production the application DB role
is granted INSERT/SELECT only on this table (docs/DEPLOYMENT.md)."""

from django.db import migrations

SQL = r"""
CREATE OR REPLACE FUNCTION audit_event_append_only() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'audit_event is append-only (%)', TG_OP;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER audit_event_no_update_delete
  BEFORE UPDATE OR DELETE ON audit_event
  FOR EACH ROW EXECUTE FUNCTION audit_event_append_only();
"""

REVERSE = r"""
DROP TRIGGER IF EXISTS audit_event_no_update_delete ON audit_event;
DROP FUNCTION IF EXISTS audit_event_append_only();
"""


class Migration(migrations.Migration):
    dependencies = [("audit", "0001_initial")]
    operations = [migrations.RunSQL(SQL, REVERSE)]
