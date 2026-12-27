from pathlib import Path

from django.core.management.base import BaseCommand, CommandError

from apps.content.services import signing
from apps.content.services.animations import AnimationsError
from apps.content.services.pack_builder import PackBuildRefused, build_pack


class Command(BaseCommand):
    help = "Build, sign and register a content pack."

    def add_arguments(self, parser):
        parser.add_argument("--channel", required=True)
        parser.add_argument("--pack-version", type=int, required=True)
        parser.add_argument("--key-id", required=True)
        parser.add_argument("--key-file", required=True, help="Pack-signing private key (base64)")
        parser.add_argument("--out", required=True)
        parser.add_argument("--media-root", required=True)
        parser.add_argument("--min-app-version", default="0.1.0")
        parser.add_argument("--expires-days", type=int, default=90)
        parser.add_argument(
            "--preview",
            action="store_true",
            help="Pack real questions that agree with the traffic rules but have no "
            "instructor review yet. Dev channel only; keep the files private.",
        )

        parser.add_argument(
            "--animations",
            help="File of animations (docs/QUESTION_ANIMATIONS.md). Dev channel only.",
        )

    def handle(self, *args, **o):
        from datetime import timedelta

        try:
            built = build_pack(
                channel=o["channel"],
                pack_version=o["pack_version"],
                signing_key_id=o["key_id"],
                signing_private_key=signing.private_from_b64(Path(o["key_file"]).read_text()),
                out_dir=Path(o["out"]),
                media_root=Path(o["media_root"]),
                minimum_app_version=o["min_app_version"],
                expires_in=timedelta(days=o["expires_days"]),
                preview=o["preview"],
                animations_file=Path(o["animations"]) if o["animations"] else None,
            )
        except (PackBuildRefused, AnimationsError) as e:
            raise CommandError(f"Pack build refused: {e}") from e
        p = built.pack
        self.stdout.write(
            f"Built {p.channel} pack {p.pack_version}: {p.size_bytes} bytes, "
            f"{p.revisions.count()} questions, synthetic={p.contains_synthetic}, "
            f"unreviewed={p.contains_unreviewed}, "
            f"sha256={p.sha256}"
        )
        if o["animations"]:
            self.stdout.write(f"{len(built.animated)} questions animated")
            if built.animations_outdated:
                self.stdout.write(
                    "Left out, the question or its answer has changed: "
                    + ", ".join(built.animations_outdated)
                )
