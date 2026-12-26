#!/usr/bin/env python3
"""Read-only inventory of first-party translation keys. Not linguistic or runtime QA."""

import argparse
import json
import re
import subprocess
import xml.etree.ElementTree as ET
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("de", "en", "es", "fr", "it", "ja", "nl", "pl", "pt", "tr")
ANDROID_TAGS = {"string", "plurals", "string-array"}
IOS_CORE = (
    "ai.request.still_waiting", "cart.account.active", "cart.account.guest",
    "cart.action.confirm_order", "cart.action.continue_securely", "cart.action.open_shop",
    "cart.action.review_order", "cart.contact.add_whatsapp", "cart.contact.title",
    "cart.message.add_optional", "cart.message.title",
)
ANDROID_CORE = (
    "ai_request_still_waiting", "app_notification_feature_unread", "app_notification_feature_mark_read",
    "production_package_sheet_packages", "production_package_sheet_edit_details",
    "production_package_sheet_request", "production_package_sheet_request_named",
    "settings_notifications_system_allowed", "settings_notifications_system_disabled",
    "settings_notifications_system_detail", "settings_notifications_system_manage",
)


PARITY_SLICE = (
    "a11y.copy_done",
    "a11y.copy_all",
    "a11y.copy_code",
    "ai.cowriter.library_add",
    "ai.cowriter.library_added",
    "shop.admin.cover_image",
    "shop.admin.product_image",
    "shop.admin.variant_image",
    "chat.search.a11y.own",
    "chat.search.a11y.close",
    "chat.search.a11y.newer",
    "chat.search.a11y.older",
    "chat.search.a11y.loaded",
    "chat.search.a11y.no_results",
    "chat.search.a11y.count",
    "chat.search.a11y.position",
    "profile.a11y.preview_loading",
    "home.ui.sync_title",
    "home.ui.sync_body",
    "home.ui.chats",
    "music.ui.songs_loading",
    "music.ui.preview_hint",
    "music.ui.catalog_error",
    "music.ui.empty_title",
    "music.ui.empty_body",
    "notifications.status.delivery_on",
    "notifications.status.delivery_off",
    "notifications.status.unsaved",
    "notifications.status.unsaved_detail",
    "notifications.status.saved_detail",
    "notifications.status.busy",
    "notifications.status.busy_detail",
    "notifications.status.loading",
    "notifications.status.loading_detail",
    "notifications.status.empty",
    "notifications.status.empty_detail",
    "notifications.status.no_match",
    "notifications.status.no_match_detail",
    "notifications.status.permission_error",
    "notifications.status.permission_error_detail",
    "notifications.status.entry",
    "notifications.status.entry_new",
    "notifications.status.saved",
    "notifications.status.unsaved_error",
    "checkout.notice.start_unknown",
    "checkout.notice.start_failed",
    "checkout.notice.order_unknown",
    "checkout.notice.order_saved_local",
    "checkout.notice.check_unknown",
    "checkout.notice.paid_local",
    "checkout.notice.expired",
    "checkout.notice.pending",
    "checkout.notice.paid",
    "checkout.notice.no_order",
    "checkout.notice.closed",
    "checkout.notice.local",
    "checkout.notice.pricing",
    "checkout.notice.address",
    "checkout.notice.close_unknown",
    "media.notice.upload_failed",
    "media.notice.link_failed",
    "media.notice.image_cleanup_failed",
    "media.notice.catalog_failed",
    "notifications.ui.filter",
    "notifications.ui.all",
    "notifications.ui.unread",
    "notifications.ui.chats",
    "notifications.ui.expanded",
    "notifications.ui.collapsed",
    "notifications.ui.error",
    "notifications.ui.read_warning",
    "notifications.ui.chats_requests",
    "notifications.ui.orders_payments",
    "notifications.ui.support_replies",
    "chat.external.session",
    "chat.external.denied",
    "chat.external.unavailable",
    "chat.external.timeout",
    "chat.external.limit",
    "chat.external.changed",
    "chat.external.missing",
    "chat.external.invalid",
    "chat.external.generic",
    "chat.external.connected_late",
    "chat.external.disconnected",
    "chat.external.transcript",
    "support.summary.active",
    "support.summary.closed",
    "support.summary.waiting",
    "support.summary.unknown",
    "support.summary.show",
    "support.summary.hide",
    "support.summary.sent_refresh",
    "ai.server.limit",
    "ai.server.invalid",
    "profile.feedback.failed",
    "profile.feedback.confirmed",
    "profile.feedback.dismiss",
    "cart.a11y.decrease",
    "cart.a11y.increase",
    "cart.a11y.quantity",
    "cart.a11y.remove",
    "support.experience.intro",
    "support.experience.subject",
    "support.experience.subject_placeholder",
    "support.experience.details",
    "support.experience.details_placeholder",
    "support.experience.subject_limit",
    "support.experience.details_limit",
    "support.experience.subject_required",
    "support.experience.details_required",
    "support.experience.review",
    "support.experience.processing",
    "support.experience.wait",
    "support.experience.unconfirmed",
    "support.experience.recovery",
    "support.experience.send",
    "support.experience.check_operation",
    "support.experience.conversation",
    "support.experience.request_sent",
    "support.states.loading_requests",
    "support.states.wait_request",
    "support.states.refresh_list",
    "support.states.empty_requests",
    "support.states.empty_team",
    "support.states.empty_customer",
    "support.states.inbox",
    "support.states.assigned",
    "support.states.contact",
    "support.states.sending",
    "support.states.loading_thread",
    "support.states.wait_thread",
    "support.states.refresh_thread",
    "support.states.empty_thread",
    "support.states.accepted",
    "support.states.peer",
    "auth.delete.reauth",
    "auth.delete.sign_in",
    "auth.delete.unavailable",
    "auth.delete.done",
    "auth.delete.failed",
    "orders.status.verification_failed",
    "orders.status.inventory_review",
    "orders.status.refunded",
    "orders.status.unknown",
)
PAIRED_CHECKOUT_AND_ACCOUNT = {
    "ai.songwriting_co_writer.your_memory": "songwriting_memory_sheet_your_memory",
    "ai.songwriting_memory.add_entry": "ai_songwriting_memory_add_entry",
    "ai.songwriting_co_writer.manage_style": "ai_songwriting_co_writer_manage_style",
    "ai.songwriting_co_writer_result.copy_line": "ai_songwriting_co_writer_result_copy_line",
    "agent.bubble.share": "agent_bubble_share",
    "chat.direct_chat_conversation.chat_actions": "direct_chat_conversation_chat_actions",
    "chat.composer.invalid_message": "chat_composer_invalid_message",
    "chat.composer.retry_delivery": "chat_composer_retry_delivery",
    "chat.composer.unconfirmed": "chat_composer_unconfirmed",
    "cart.default.country": "cart_default_country",
    "common.clear_search": "common_clear_search",
    "home.recovery.sync_paused": "home_recovery_sync_paused",
    "music.player.expand": "music_player_expand",
    "music.player.collapse": "music_player_collapse",
    "music.player.close": "music_player_close",
    "settings.personal.choose": "settings_personal_choose",
    "settings.notifications.manage": "settings_notifications_system_manage",
    "home.public.profile": "home_public_profile",
    "home.public.standard": "home_public_standard",
    "settings.ai_persona.slot.front": "settings_ai_persona_slot_front",
    "settings.ai_persona.slot.left": "settings_ai_persona_slot_left",
    "settings.ai_persona.slot.right": "settings_ai_persona_slot_right",
    "settings.ai_persona.slot.profile": "settings_ai_persona_slot_profile",
    "settings.ai_persona.slot.body": "settings_ai_persona_slot_body",
    "settings.ai_persona.section.photos": "settings_ai_persona_section_photos",
    "settings.ai_persona.photos_footer": "settings_ai_persona_photos_footer",
    "settings.ai_persona.traits": "settings_ai_persona_traits",
    "settings.ai_persona.section.traits": "settings_ai_persona_section_traits",
    "settings.ai_persona.traits_footer": "settings_ai_persona_traits_footer",
    "home.horizon.statement": "home_horizon_statement",
    "home.horizon.caption": "home_horizon_caption",
    "home.toolbar.workflow": "home_topbar_workflow_a11y",
    "settings.area.account_detail": "settings_area_account_detail",
    "settings.area.tools_detail": "settings_area_tools_detail",
    "settings.area.owner_detail": "settings_area_owner_detail",
    "music.search.empty_title": "music_search_empty_title",
    "common.clear_search": "common_clear_search",
    "music.tracks.more": "music_tracks_more",
    "music.tracks.less": "music_tracks_less",
    "music.related.expanded": "music_related_expanded",
    "music.related.collapsed": "music_related_collapsed",
    "music.related.more": "music_related_more",
    "artist.workspace.songs": "media_catalog_tracks",
    "artist.catalog.title": "media_catalog_title",
    "artist.catalog.empty": "media_catalog_empty",
    "music.catalog.search_hint": "media_catalog_search",
    "video.catalog.all": "media_catalog_all",
    "video.catalog.videos": "media_catalog_videos",
    "video.catalog.reset": "media_catalog_reset",
    "artist.catalog.more": "media_catalog_more",
    "settings.notifications.allow": "settings_notifications_allow",
    "videohub.youtube.loading": "media_embed_loading",
    "videohub.youtube.slow": "media_embed_slow",
    "videohub.youtube.load_failed": "media_embed_failed",
    "videohub.youtube.restrictions": "media_embed_restrictions",
    "videohub.youtube.reload": "media_embed_reload",
    "artist.catalog.error": "media_catalog_failed",
    "artist.catalog.retry": "media_catalog_retry",
    "cart.browser.open_failed": "cart_checkout_link_open_failed",
    "video.player.invalid.title": "video_player_invalid_title",
    "video.player.invalid.body": "video_player_invalid_body",
    "music.player.failed": "music_player_failed",
    "ai.server.access_denied": "ai_server_access_denied",
    "ai.server.sign_in": "ai_server_sign_in",
    "ai.server.unavailable": "ai_server_unavailable",
    "ai.server.timeout": "ai_server_timeout",
    "ai.server.internal": "ai_server_internal",
    "common.remove": "common_remove",
    "profile.validation.username_required": "auth_validation_username_required",
    "cart.readiness.ready": "cart_readiness_ready",
    "cart.readiness.paused": "cart_readiness_paused",
    "cart.readiness.fields_open": "cart_readiness_fields_open",
    "cart.readiness.payment_open": "cart_readiness_payment_open",
    "cart.readiness.review": "cart_readiness_check",
    "cart.readiness.detail.ready": "cart_readiness_detail_ready",
    "cart.readiness.detail.paused": "cart_readiness_detail_paused",
    "cart.readiness.detail.fields_open": "cart_readiness_detail_fields",
    "cart.readiness.detail.payment_open": "cart_readiness_detail_payment",
    "cart.readiness.detail.review": "cart_readiness_detail_check",
    "cart.shipping.title": "cart_shipping_title",
    "cart.summary.title": "cart_summary_title",
    "cart.shipping.add_address_extra": "cart_shipping_add_address_extra",
    "cart.pricing.subtotal": "cart_summary_subtotal",
    "cart.pricing.shipping_zone": "cart_summary_shipping_zone",
    "cart.pricing.shipping": "cart_summary_shipping",
    "cart.pricing.total": "cart_summary_total",
    "cart.shipping.error.country_missing": "shipping_error_country_required",
    "cart.shipping.error.country_unrecognized": "shipping_error_country_unrecognized",
    "cart.shipping.error.items_missing": "shipping_error_items_missing",
    "settings.delete_account.confirm": "settings_account_delete_confirm",
    "orders.meta.payment_method": "order_label_payment_method",
    "orders.meta.payment_status": "order_label_payment_status",
    "orders.meta.fulfillment_status": "order_label_fulfillment_status",
    "orders.meta.tracking_number": "order_label_tracking_number",
}


ANDROID_MUSIC_CATALOG = (
    "string/media_catalog_all_categories",
    "string/media_catalog_no_results",
    "string/media_catalog_shorts",
    "string/media_catalog_tracks_loading",
    "string/media_catalog_watch",
    "string/media_category_music",
    "string/music_entry_artist",
    "string/music_entry_focus",
    "plurals/media_catalog_results",
    "plurals/media_catalog_related",
)


def plist(path):
    return json.loads(subprocess.check_output(
        ["plutil", "-convert", "json", "-o", "-", "--", str(path)], text=True,
    ))


def ios(locale):
    directory = ROOT / "Skydown App" / f"{locale}.lproj"
    return {
        f"{kind}/{key}": value
        for kind, filename in (("string", "Localizable.strings"), ("plural", "Localizable.stringsdict"))
        for key, value in plist(directory / filename).items()
    }


def android(locale):
    base = ROOT / "androidApp" / "src" / "main" / "res"
    directory = base / ("values" if locale == "en" else f"values-{locale}")
    assert directory.is_dir(), f"Missing resource directory: {directory}"
    result = {}
    for path in sorted(directory.glob("*.xml")):
        for item in ET.parse(path).getroot():
            if item.tag not in ANDROID_TAGS or item.get("translatable") == "false":
                continue
            name = item.get("name")
            if not name:
                continue
            key = f"{item.tag}/{name}"
            if key in result:
                raise ValueError(f"{path}: repeated Android resource {key}")
            if item.tag == "string":
                result[key] = "".join(item.itertext()).strip()
            elif item.tag == "plurals":
                result[key] = {child.get("quantity"): "".join(child.itertext()).strip() for child in item}
            else:
                result[key] = ["".join(child.itertext()).strip() for child in item]
    return result


def inventory(read):
    locales = {locale: read(locale) for locale in LOCALES}
    primary = locales["en"]
    union = primary.keys() | locales["de"].keys()
    return {
        "deOnly": sorted(locales["de"].keys() - primary.keys()),
        "referenceKeys": len(union),
        "locales": {
            locale: {
                "declared": len(entries),
                "missing": sorted(union - entries.keys()),
                "empty": sorted(key for key, value in entries.items() if isinstance(value, str) and not value.strip()),
                # Identical resources include brands, acronyms and punctuation, not necessarily translation defects.
                "sameAsEnglish": sorted(key for key in entries.keys() & primary.keys()
                                        if locale != "en" and entries[key] == primary[key]),
            }
            for locale, entries in locales.items()
        },
    }


def check_core_slice():
    failures = []
    for platform, read, keys in (("iOS", ios, IOS_CORE), ("Android", android, ANDROID_CORE)):
        for locale in LOCALES:
            resources = read(locale)
            for key in keys:
                value = resources.get(f"string/{key}", "")
                argument = key == "production_package_sheet_request_named"
                if not value.strip() or (argument and (value.count("%1$s") != 1 or value.count("%") != 1)):
                    failures.append(f"{platform}/{locale}/{key}: missing text or invalid name placeholder")
    if failures:
        raise SystemExit("\n".join(failures))
    print("Selected checkout, Godai, package and notification keys present in all ten locale resources.")


def check_parity_slice():
    failures = []
    for locale in LOCALES:
        apple, google = ios(locale), android(locale)
        for key in ANDROID_MUSIC_CATALOG:
            value = google.get(key)
            if not value:
                failures.append(f"Android/{locale}/{key}: missing catalog copy")
            elif key.startswith("plurals/") and ("other" not in value or any(
                item.count("%d") != 1 for item in value.values()
            )):
                failures.append(f"Android/{locale}/{key}: invalid plural count format")
        for key in PARITY_SLICE:
            left = apple.get(f"string/{key}", "")
            right = google.get(f"string/{key.replace('.', '_')}", "")
            if not left.strip() or left.replace("%d", "%1$d") != right.replace("\\'", "'"):
                failures.append(f"{locale}/{key}: missing or different text")
            if key == "cart.a11y.quantity" and (left.count("%d") != 1 or right.count("%1$d") != 1):
                failures.append(f"{locale}/{key}: invalid quantity placeholder")
        for key, android_key in PAIRED_CHECKOUT_AND_ACCOUNT.items():
            left = apple.get(f"string/{key}", "")
            right = google.get(f"string/{android_key}", "")
            if not left.strip() or not right.strip():
                failures.append(f"{locale}/{key}: missing paired resource")
            if key == "cart.shipping.error.country_unrecognized" and (
                left.count("%@") != 1 or right.count("%1$s") != 1
            ):
                failures.append(f"{locale}/{key}: invalid country placeholder")
    if failures:
        raise SystemExit("\n".join(failures))
    print(f"Native UI parity: {len(PARITY_SLICE)} matched strings and "
          f"{len(PAIRED_CHECKOUT_AND_ACCOUNT)} paired resources in all ten locales.")


def check_complete_coverage():
    failures = []
    for platform, reader in (("iOS", ios), ("Android", android)):
        audit = inventory(reader)
        if platform == "iOS":
            shipping = ROOT / "Skydown App/Services/Commerce/ShippingService.swift"
            country_key = "string/cart.default.country"
            alias_pattern = r'"([^"]+)"\s*:\s*"DE"'
        else:
            shipping = ROOT / "androidApp/src/main/java/com/nash/skyos/data/ShippingService.kt"
            country_key = "string/cart_default_country"
            alias_pattern = r'"([^"]+)"\s*to\s*"DE"'
        germany_aliases = set(re.findall(alias_pattern, shipping.read_text(encoding="utf-8")))
        for locale, result in audit["locales"].items():
            for key in result["missing"] + result["empty"]:
                failures.append(f"{platform}/{locale}/{key}: missing or empty")
            resources = reader(locale)
            default_country = resources.get(country_key, "").strip().lower()
            if default_country not in germany_aliases:
                failures.append(f"{platform}/{locale}/{country_key}: default must resolve to DE")
            for suffix, expected in (("count", ("%1$d",)), ("position", ("%1$d", "%2$d"))):
                key = "chat.search.a11y." + suffix
                if platform == "Android":
                    key = key.replace(".", "_")
                value = resources.get(f"string/{key}", "")
                if value.count("%") != len(expected) or any(value.count(arg) != 1 for arg in expected):
                    failures.append(f"{platform}/{locale}/{key}: invalid search count placeholders")
    if failures:
        raise SystemExit("\n".join(failures))
    print("All ten locales have the full DE/EN reference inventory on iOS and Android.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--json", action="store_true", help="Include exact resource keys for triage.")
    modes.add_argument("--check-core-slice", action="store_true", help="Require the explicitly listed localized controls.")
    modes.add_argument("--check-account-checkout-support", action="store_true", help="Require ten-locale coverage and shared copy for this UI slice.")
    modes.add_argument("--check-complete-coverage", action="store_true", help="Require the full DE/EN inventory in all ten locale resources.")
    args = parser.parse_args()
    if args.check_core_slice:
        check_core_slice()
        return
    if args.check_account_checkout_support:
        check_parity_slice()
        return
    if args.check_complete_coverage:
        check_complete_coverage()
        return
    report = {"iOS": inventory(ios), "Android": inventory(android)}
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
        return
    print("Keys only. EN+DE union is a triage reference, not a count of translated screens.")
    for platform, result in report.items():
        print(f"\n{platform}: {result['referenceKeys']} reference keys, {len(result['deOnly'])} DE-only keys")
        print("| Locale | Keys present | Missing | Empty | Identical to EN* |")
        print("| --- | ---: | ---: | ---: | ---: |")
        for locale, data in result["locales"].items():
            print(f"| {locale} | {data['declared']} | {len(data['missing'])} | "
                  f"{len(data['empty'])} | {len(data['sameAsEnglish'])} |")
    print("\n* Review candidates only. Runtime fallback, artwork, translations and external copy are not verified.")


if __name__ == "__main__":
    main()
