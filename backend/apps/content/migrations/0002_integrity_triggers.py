"""Database-level integrity (docs/DATABASE_SCHEMA.md §2, correction 6).

- Revisions are immutable once they leave `draft` (only workflow columns
  may change) and can never be deleted.
- Translations, options and media of a non-draft revision cannot be
  inserted, changed or deleted.
- A revision can leave `draft` only with 2-5 options and exactly one correct.
"""

from django.contrib.postgres.operations import TrigramExtension
from django.db import migrations

SQL = r"""
CREATE OR REPLACE FUNCTION content_revision_guard() RETURNS trigger AS $$
DECLARE n_opts int; n_correct int;
BEGIN
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'content revisions are never deleted (revision %)', OLD.id;
  END IF;
  IF OLD.status <> 'draft' THEN
    IF NEW.question_id IS DISTINCT FROM OLD.question_id
       OR NEW.revision_no IS DISTINCT FROM OLD.revision_no
       OR NEW.difficulty IS DISTINCT FROM OLD.difficulty
       OR NEW.question_type IS DISTINCT FROM OLD.question_type
       OR NEW.effective_from IS DISTINCT FROM OLD.effective_from
       OR NEW.effective_until IS DISTINCT FROM OLD.effective_until
       OR NEW.content_hash IS DISTINCT FROM OLD.content_hash
       OR NEW.author_id IS DISTINCT FROM OLD.author_id
       OR NEW.change_note IS DISTINCT FROM OLD.change_note THEN
      RAISE EXCEPTION 'revision % is immutable once it leaves draft', OLD.id;
    END IF;
    IF NEW.status = 'draft' THEN
      RAISE EXCEPTION 'revision % cannot return to draft', OLD.id;
    END IF;
  ELSIF NEW.status <> 'draft' THEN
    SELECT count(*), count(*) FILTER (WHERE is_correct)
      INTO n_opts, n_correct FROM content_answeroption WHERE revision_id = NEW.id;
    IF n_opts < 2 OR n_opts > 5 OR n_correct <> 1 THEN
      RAISE EXCEPTION 'revision % needs 2-5 options and exactly one correct (has %/%)',
        NEW.id, n_opts, n_correct;
    END IF;
  END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;

CREATE TRIGGER content_revision_guard
BEFORE UPDATE OR DELETE ON content_questionrevision
FOR EACH ROW EXECUTE FUNCTION content_revision_guard();

CREATE OR REPLACE FUNCTION content_revision_child_guard() RETURNS trigger AS $$
DECLARE rev uuid; st text;
BEGIN
  IF TG_TABLE_NAME = 'content_answeroptiontranslation' THEN
    SELECT o.revision_id INTO rev FROM content_answeroption o
     WHERE o.id = COALESCE(NEW.option_id, OLD.option_id);
  ELSIF TG_OP = 'DELETE' THEN
    rev := OLD.revision_id;
  ELSE
    rev := NEW.revision_id;
  END IF;
  SELECT status INTO st FROM content_questionrevision WHERE id = rev;
  IF st IS NOT NULL AND st <> 'draft' THEN
    RAISE EXCEPTION 'content of revision % is immutable (status %)', rev, st;
  END IF;
  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;
"""

CHILD_TABLES = [
    "content_questiontranslation",
    "content_answeroption",
    "content_answeroptiontranslation",
    "content_revisionmedia",
]

CHILD_SQL = "".join(
    f"""
CREATE TRIGGER {t}_guard BEFORE INSERT OR UPDATE OR DELETE ON {t}
FOR EACH ROW EXECUTE FUNCTION content_revision_child_guard();
"""
    for t in CHILD_TABLES
)

REVERSE = (
    "".join(f"DROP TRIGGER IF EXISTS {t}_guard ON {t};" for t in CHILD_TABLES)
    + "DROP TRIGGER IF EXISTS content_revision_guard ON content_questionrevision;"
    + "DROP FUNCTION IF EXISTS content_revision_child_guard();"
    + "DROP FUNCTION IF EXISTS content_revision_guard();"
)


class Migration(migrations.Migration):
    dependencies = [("content", "0001_initial")]

    operations = [
        TrigramExtension(),
        migrations.RunSQL(SQL + CHILD_SQL, REVERSE),
    ]
