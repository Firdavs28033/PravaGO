import json
from pathlib import Path

from django.core.management.base import BaseCommand, CommandError

from apps.content.services.question_bank import BankError, convert


def _load(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


class Command(BaseCommand):
    help = (
        "Convert a licensed partner question bank into an import file of drafts "
        "(docs/QUESTION_BANK_IMPORT.md). Keep the input and the output out of Git."
    )

    def add_arguments(self, parser):
        parser.add_argument("bank", help="questions.json of the bank")
        parser.add_argument("--originals", required=True, help="Directory with the partner's rows")
        parser.add_argument("--enrichment", required=True, help="JSON: question id -> our data")
        parser.add_argument("--profile", required=True, help="JSON: licence, source, topics, rules")
        parser.add_argument("--media-root", required=True)
        parser.add_argument("--out-dir", required=True, help="Gets questions.json and images")

    def handle(self, *args, **o):
        originals = {
            row["id"]: row for p in Path(o["originals"]).glob("[0-9]*.json") for row in _load(p)
        }
        out = Path(o["out_dir"])
        out.mkdir(parents=True, exist_ok=True)
        try:
            payload, todo = convert(
                _load(o["bank"]),
                originals=originals,
                enrichment={int(k): v for k, v in _load(o["enrichment"]).items()},
                profile=_load(o["profile"]),
                media_root=Path(o["media_root"]),
                out_root=out,
            )
        except BankError as e:
            raise CommandError(str(e)) from e
        (out / "questions.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1), encoding="utf-8"
        )
        self.stdout.write(f"{len(payload['questions'])} questions, {len(payload['media'])} images")
        for k, n in sorted(todo.items()):
            self.stdout.write(f"{k}: {n}")
