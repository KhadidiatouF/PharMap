-- CreateEnum
CREATE TYPE "user_role" AS ENUM ('patient', 'pharmacist', 'admin');

-- CreateEnum
CREATE TYPE "admin_level" AS ENUM ('moderator', 'super_admin');

-- CreateEnum
CREATE TYPE "user_status" AS ENUM ('pending_verification', 'active', 'suspended', 'deleted');

-- CreateEnum
CREATE TYPE "otp_channel" AS ENUM ('sms', 'email');

-- CreateEnum
CREATE TYPE "otp_purpose" AS ENUM ('signup', 'login', 'reset_password', 'change_phone', 'change_email');

-- CreateEnum
CREATE TYPE "pharmacy_status" AS ENUM ('draft', 'pending_review', 'verified', 'rejected', 'unclaimed', 'suspended', 'closed_permanently');

-- CreateEnum
CREATE TYPE "pharmacy_source" AS ENUM ('pharmacist_signup', 'admin_created', 'import');

-- CreateEnum
CREATE TYPE "member_role" AS ENUM ('owner', 'staff');

-- CreateEnum
CREATE TYPE "member_status" AS ENUM ('active', 'removed');

-- CreateEnum
CREATE TYPE "document_type" AS ENUM ('opening_license', 'order_card', 'owner_id', 'proof_of_address', 'duty_schedule', 'other');

-- CreateEnum
CREATE TYPE "document_status" AS ENUM ('pending', 'approved', 'rejected', 'expired');

-- CreateEnum
CREATE TYPE "opening_exception_type" AS ENUM ('closed', 'special_hours');

-- CreateEnum
CREATE TYPE "duty_shift_type" AS ENUM ('night', 'weekend', 'holiday', 'full_day');

-- CreateEnum
CREATE TYPE "duty_shift_status" AS ENUM ('pending', 'approved', 'rejected', 'cancelled');

-- CreateEnum
CREATE TYPE "duty_shift_source" AS ENUM ('admin_entry', 'csv_import', 'pharmacist_declaration');

-- CreateEnum
CREATE TYPE "product_form" AS ENUM ('tablet', 'capsule', 'syrup', 'injection', 'cream', 'drops', 'suppository', 'powder', 'device', 'other');

-- CreateEnum
CREATE TYPE "product_type" AS ENUM ('medicine', 'parapharmacy', 'medical_device');

-- CreateEnum
CREATE TYPE "product_status" AS ENUM ('active', 'hidden', 'merged');

-- CreateEnum
CREATE TYPE "suggestion_status" AS ENUM ('pending', 'approved', 'linked', 'rejected');

-- CreateEnum
CREATE TYPE "availability" AS ENUM ('available', 'limited', 'unavailable');

-- CreateEnum
CREATE TYPE "availability_source" AS ENUM ('manual', 'bulk_confirm', 'csv_import', 'integration');

-- CreateEnum
CREATE TYPE "report_reason" AS ENUM ('wrong_hours', 'wrong_phone', 'wrong_location', 'permanently_closed', 'wrong_availability', 'other');

-- CreateEnum
CREATE TYPE "report_status" AS ENUM ('received', 'in_progress', 'resolved', 'rejected');

-- CreateEnum
CREATE TYPE "report_priority" AS ENUM ('normal', 'high');

-- CreateEnum
CREATE TYPE "search_type" AS ENUM ('pharmacy', 'product');

-- CreateEnum
CREATE TYPE "product_alert_status" AS ENUM ('active', 'triggered', 'expired', 'cancelled');

-- CreateEnum
CREATE TYPE "pharmacy_event_type" AS ENUM ('profile_view', 'call_click', 'whatsapp_click', 'directions_click', 'share', 'favorite_add', 'product_result_impression');

-- CreateEnum
CREATE TYPE "platform" AS ENUM ('web', 'pwa');

-- CreateEnum
CREATE TYPE "subscription_status" AS ENUM ('trial', 'active', 'past_due', 'cancelled', 'expired');

-- CreateEnum
CREATE TYPE "billing_cycle" AS ENUM ('monthly', 'yearly', 'manual');

-- CreateEnum
CREATE TYPE "invoice_status" AS ENUM ('draft', 'issued', 'paid', 'void');

-- CreateEnum
CREATE TYPE "payment_provider" AS ENUM ('wave', 'orange_money', 'card', 'bank_transfer', 'cash');

-- CreateEnum
CREATE TYPE "payment_status" AS ENUM ('pending', 'succeeded', 'failed', 'refunded');

-- CreateEnum
CREATE TYPE "reservation_status" AS ENUM ('requested', 'accepted', 'rejected', 'picked_up', 'expired', 'cancelled');

-- CreateEnum
CREATE TYPE "conversation_status" AS ENUM ('open', 'closed', 'blocked');

-- CreateEnum
CREATE TYPE "announcement_audience" AS ENUM ('all', 'patients', 'pharmacists');

-- CreateEnum
CREATE TYPE "announcement_level" AS ENUM ('info', 'warning', 'critical');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "role" "user_role" NOT NULL,
    "admin_level" "admin_level",
    "first_name" VARCHAR(80) NOT NULL,
    "last_name" VARCHAR(80) NOT NULL,
    "phone" VARCHAR(20),
    "phone_verified_at" TIMESTAMPTZ,
    "email" VARCHAR(255),
    "email_verified_at" TIMESTAMPTZ,
    "password_hash" VARCHAR(255),
    "google_id" VARCHAR(255),
    "avatar_url" VARCHAR(500),
    "order_number" VARCHAR(50),
    "status" "user_status" NOT NULL DEFAULT 'pending_verification',
    "suspension_reason" TEXT,
    "locale" VARCHAR(5) NOT NULL DEFAULT 'fr',
    "default_neighborhood_id" UUID,
    "default_radius_km" SMALLINT NOT NULL DEFAULT 5,
    "save_search_history" BOOLEAN NOT NULL DEFAULT true,
    "two_factor_secret" VARCHAR(255),
    "failed_login_count" SMALLINT NOT NULL DEFAULT 0,
    "locked_until" TIMESTAMPTZ,
    "last_login_at" TIMESTAMPTZ,
    "terms_accepted_at" TIMESTAMPTZ NOT NULL,
    "terms_version" VARCHAR(20) NOT NULL,
    "deleted_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_sessions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "refresh_token_hash" VARCHAR(255) NOT NULL,
    "device_label" VARCHAR(120),
    "ip_address" INET,
    "user_agent" TEXT,
    "expires_at" TIMESTAMPTZ NOT NULL,
    "revoked_at" TIMESTAMPTZ,
    "last_used_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "otp_codes" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID,
    "channel" "otp_channel" NOT NULL,
    "destination" VARCHAR(255) NOT NULL,
    "purpose" "otp_purpose" NOT NULL,
    "code_hash" VARCHAR(255) NOT NULL,
    "attempts" SMALLINT NOT NULL DEFAULT 0,
    "expires_at" TIMESTAMPTZ NOT NULL,
    "consumed_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "otp_codes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notification_preferences" (
    "user_id" UUID NOT NULL,
    "type" VARCHAR(50) NOT NULL,
    "push_enabled" BOOLEAN NOT NULL DEFAULT true,
    "sms_enabled" BOOLEAN NOT NULL DEFAULT false,
    "email_enabled" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "notification_preferences_pkey" PRIMARY KEY ("user_id","type")
);

-- CreateTable
CREATE TABLE "push_subscriptions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "endpoint" TEXT NOT NULL,
    "p256dh_key" VARCHAR(255) NOT NULL,
    "auth_key" VARCHAR(255) NOT NULL,
    "user_agent" TEXT,
    "last_success_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "push_subscriptions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "duty_zones" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "region_id" UUID NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "boundary" geography(MultiPolygon, 4326),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "duty_zones_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "duty_zone_communes" (
    "duty_zone_id" UUID NOT NULL,
    "commune_id" UUID NOT NULL,

    CONSTRAINT "duty_zone_communes_pkey" PRIMARY KEY ("duty_zone_id","commune_id")
);

-- CreateTable
CREATE TABLE "pharmacies" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" VARCHAR(150) NOT NULL,
    "slug" VARCHAR(180) NOT NULL,
    "description" VARCHAR(300),
    "license_number" VARCHAR(80),
    "status" "pharmacy_status" NOT NULL DEFAULT 'draft',
    "status_reason" TEXT,
    "verified_at" TIMESTAMPTZ,
    "verified_by" UUID,
    "address_line" VARCHAR(255) NOT NULL,
    "landmark" VARCHAR(255),
    "neighborhood_id" UUID,
    "commune_id" UUID NOT NULL,
    "duty_zone_id" UUID,
    "location" geography(Point, 4326) NOT NULL,
    "phone_primary" VARCHAR(20) NOT NULL,
    "phone_secondary" VARCHAR(20),
    "whatsapp" VARCHAR(20),
    "email" VARCHAR(255),
    "website" VARCHAR(255),
    "cover_photo_url" VARCHAR(500),
    "is_24h" BOOLEAN NOT NULL DEFAULT false,
    "can_self_declare_duty" BOOLEAN NOT NULL DEFAULT false,
    "current_plan_code" VARCHAR(30) NOT NULL DEFAULT 'free',
    "freshness_score" SMALLINT,
    "profile_completeness" SMALLINT NOT NULL DEFAULT 0,
    "source" "pharmacy_source" NOT NULL,
    "last_activity_at" TIMESTAMPTZ,
    "deleted_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pharmacies_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_members" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "member_role" "member_role" NOT NULL,
    "status" "member_status" NOT NULL DEFAULT 'active',
    "invited_by" UUID,
    "joined_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pharmacy_members_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_invitations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "invited_by" UUID NOT NULL,
    "destination" VARCHAR(255) NOT NULL,
    "token_hash" VARCHAR(255) NOT NULL,
    "member_role" "member_role" NOT NULL DEFAULT 'staff',
    "expires_at" TIMESTAMPTZ NOT NULL,
    "accepted_at" TIMESTAMPTZ,
    "accepted_by" UUID,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pharmacy_invitations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_documents" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "uploaded_by" UUID NOT NULL,
    "type" "document_type" NOT NULL,
    "file_key" VARCHAR(500) NOT NULL,
    "file_name" VARCHAR(255) NOT NULL,
    "mime_type" VARCHAR(100) NOT NULL,
    "size_bytes" INTEGER NOT NULL,
    "status" "document_status" NOT NULL DEFAULT 'pending',
    "review_note" TEXT,
    "reviewed_by" UUID,
    "reviewed_at" TIMESTAMPTZ,
    "expires_on" DATE,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pharmacy_documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_photos" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "url" VARCHAR(500) NOT NULL,
    "position" SMALLINT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pharmacy_photos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "services" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" VARCHAR(50) NOT NULL,
    "label" VARCHAR(100) NOT NULL,
    "icon" VARCHAR(50),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "position" SMALLINT NOT NULL,

    CONSTRAINT "services_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_services" (
    "pharmacy_id" UUID NOT NULL,
    "service_id" UUID NOT NULL,

    CONSTRAINT "pharmacy_services_pkey" PRIMARY KEY ("pharmacy_id","service_id")
);

-- CreateTable
CREATE TABLE "payment_methods" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" VARCHAR(50) NOT NULL,
    "label" VARCHAR(100) NOT NULL,
    "icon" VARCHAR(50),
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "payment_methods_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_payment_methods" (
    "pharmacy_id" UUID NOT NULL,
    "payment_method_id" UUID NOT NULL,

    CONSTRAINT "pharmacy_payment_methods_pkey" PRIMARY KEY ("pharmacy_id","payment_method_id")
);

-- CreateTable
CREATE TABLE "opening_hours" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "day_of_week" SMALLINT NOT NULL,
    "opens_at" TIME(0) NOT NULL,
    "closes_at" TIME(0) NOT NULL,
    "slot_index" SMALLINT NOT NULL,

    CONSTRAINT "opening_hours_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "opening_exceptions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,
    "type" "opening_exception_type" NOT NULL,
    "slots" JSONB,
    "public_reason" VARCHAR(150),
    "created_by" UUID NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "opening_exceptions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "public_holidays" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "country_code" CHAR(2) NOT NULL DEFAULT 'SN',
    "date" DATE NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "is_estimated" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "public_holidays_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "duty_shifts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "duty_zone_id" UUID,
    "starts_at" TIMESTAMPTZ NOT NULL,
    "ends_at" TIMESTAMPTZ NOT NULL,
    "type" "duty_shift_type" NOT NULL,
    "status" "duty_shift_status" NOT NULL,
    "source" "duty_shift_source" NOT NULL,
    "declared_by" UUID,
    "reviewed_by" UUID,
    "review_note" TEXT,
    "document_id" UUID,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "duty_shifts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_categories" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "parent_id" UUID,
    "name" VARCHAR(100) NOT NULL,
    "slug" VARCHAR(120) NOT NULL,
    "position" SMALLINT NOT NULL,

    CONSTRAINT "product_categories_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "products" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "category_id" UUID,
    "brand_name" VARCHAR(150) NOT NULL,
    "inn_name" VARCHAR(150),
    "strength" VARCHAR(60),
    "form" "product_form" NOT NULL,
    "packaging" VARCHAR(100),
    "manufacturer" VARCHAR(150),
    "cip_code" VARCHAR(20),
    "ean_code" VARCHAR(20),
    "product_type" "product_type" NOT NULL,
    "requires_prescription" BOOLEAN NOT NULL DEFAULT false,
    "image_url" VARCHAR(500),
    "status" "product_status" NOT NULL DEFAULT 'active',
    "merged_into_id" UUID,
    "search_vector" tsvector,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "products_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_synonyms" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "product_id" UUID NOT NULL,
    "term" VARCHAR(150) NOT NULL,

    CONSTRAINT "product_synonyms_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_suggestions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "suggested_by" UUID NOT NULL,
    "pharmacy_id" UUID,
    "brand_name" VARCHAR(150) NOT NULL,
    "inn_name" VARCHAR(150),
    "strength" VARCHAR(60),
    "form" VARCHAR(60),
    "manufacturer" VARCHAR(150),
    "photo_url" VARCHAR(500),
    "status" "suggestion_status" NOT NULL DEFAULT 'pending',
    "resulting_product_id" UUID,
    "reviewed_by" UUID,
    "review_note" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "product_suggestions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_products" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "availability" "availability" NOT NULL,
    "confirmed_at" TIMESTAMPTZ NOT NULL,
    "updated_by" UUID NOT NULL,
    "update_source" "availability_source" NOT NULL,
    "price_xof" INTEGER,
    "quantity" INTEGER,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pharmacy_products_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "availability_history" (
    "id" BIGSERIAL NOT NULL,
    "pharmacy_product_id" UUID NOT NULL,
    "old_availability" "availability",
    "new_availability" "availability" NOT NULL,
    "changed_by" UUID NOT NULL,
    "source" "availability_source" NOT NULL,
    "changed_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "availability_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "favorites" (
    "user_id" UUID NOT NULL,
    "pharmacy_id" UUID NOT NULL,
    "notify_on_duty" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "favorites_pkey" PRIMARY KEY ("user_id","pharmacy_id")
);

-- CreateTable
CREATE TABLE "reports" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "reporter_id" UUID NOT NULL,
    "reason" "report_reason" NOT NULL,
    "product_id" UUID,
    "comment" VARCHAR(500),
    "photo_url" VARCHAR(500),
    "status" "report_status" NOT NULL DEFAULT 'received',
    "priority" "report_priority" NOT NULL DEFAULT 'normal',
    "handled_by" UUID,
    "resolution_note" TEXT,
    "pharmacist_response" TEXT,
    "resolved_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reports_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "search_logs" (
    "id" BIGSERIAL NOT NULL,
    "user_id" UUID,
    "anonymous_id" UUID,
    "search_type" "search_type" NOT NULL,
    "query" VARCHAR(200) NOT NULL,
    "product_id" UUID,
    "location" geography(Point, 4326),
    "radius_km" SMALLINT,
    "results_count" INTEGER NOT NULL,
    "hidden_from_history" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "search_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_alerts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "center" geography(Point, 4326) NOT NULL,
    "radius_km" SMALLINT NOT NULL,
    "status" "product_alert_status" NOT NULL,
    "last_notified_at" TIMESTAMPTZ,
    "expires_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "product_alerts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "type" VARCHAR(50) NOT NULL,
    "title" VARCHAR(150) NOT NULL,
    "body" VARCHAR(500) NOT NULL,
    "data" JSONB,
    "channels_sent" VARCHAR(50)[],
    "read_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_events" (
    "id" BIGSERIAL NOT NULL,
    "pharmacy_id" UUID NOT NULL,
    "event_type" "pharmacy_event_type" NOT NULL,
    "product_id" UUID,
    "user_id" UUID,
    "anonymous_id" UUID,
    "platform" "platform" NOT NULL,
    "occurred_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pharmacy_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pharmacy_daily_stats" (
    "pharmacy_id" UUID NOT NULL,
    "date" DATE NOT NULL,
    "profile_views" INTEGER NOT NULL DEFAULT 0,
    "call_clicks" INTEGER NOT NULL DEFAULT 0,
    "whatsapp_clicks" INTEGER NOT NULL DEFAULT 0,
    "directions_clicks" INTEGER NOT NULL DEFAULT 0,
    "favorite_adds" INTEGER NOT NULL DEFAULT 0,
    "product_impressions" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "pharmacy_daily_stats_pkey" PRIMARY KEY ("pharmacy_id","date")
);

-- CreateTable
CREATE TABLE "plans" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "code" VARCHAR(30) NOT NULL,
    "name" VARCHAR(60) NOT NULL,
    "description" TEXT,
    "monthly_price_xof" INTEGER NOT NULL DEFAULT 0,
    "yearly_price_xof" INTEGER,
    "features" JSONB NOT NULL,
    "is_public" BOOLEAN NOT NULL DEFAULT true,
    "position" SMALLINT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "plans_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "subscriptions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "pharmacy_id" UUID NOT NULL,
    "plan_id" UUID NOT NULL,
    "status" "subscription_status" NOT NULL,
    "billing_cycle" "billing_cycle" NOT NULL,
    "starts_at" TIMESTAMPTZ NOT NULL,
    "ends_at" TIMESTAMPTZ,
    "trial_ends_at" TIMESTAMPTZ,
    "cancelled_at" TIMESTAMPTZ,
    "activated_by" UUID,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "subscriptions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "invoices" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "subscription_id" UUID NOT NULL,
    "number" VARCHAR(30) NOT NULL,
    "amount_xof" INTEGER NOT NULL,
    "period_start" DATE NOT NULL,
    "period_end" DATE NOT NULL,
    "status" "invoice_status" NOT NULL,
    "issued_at" TIMESTAMPTZ,
    "paid_at" TIMESTAMPTZ,
    "pdf_key" VARCHAR(500),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "invoices_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoice_id" UUID NOT NULL,
    "provider" "payment_provider" NOT NULL,
    "provider_reference" VARCHAR(120),
    "amount_xof" INTEGER NOT NULL,
    "status" "payment_status" NOT NULL,
    "raw_payload" JSONB,
    "paid_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reservations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "pharmacy_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "quantity" SMALLINT NOT NULL DEFAULT 1,
    "patient_message" VARCHAR(300),
    "status" "reservation_status" NOT NULL,
    "rejection_reason" VARCHAR(200),
    "response_deadline" TIMESTAMPTZ NOT NULL,
    "pickup_deadline" TIMESTAMPTZ,
    "responded_by" UUID,
    "responded_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "reservations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "conversations" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "pharmacy_id" UUID NOT NULL,
    "reservation_id" UUID,
    "last_message_at" TIMESTAMPTZ,
    "status" "conversation_status" NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "conversations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "messages" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "conversation_id" UUID NOT NULL,
    "sender_id" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "attachment_key" VARCHAR(500),
    "read_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "messages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_logs" (
    "id" BIGSERIAL NOT NULL,
    "actor_id" UUID,
    "action" VARCHAR(80) NOT NULL,
    "entity_type" VARCHAR(50) NOT NULL,
    "entity_id" UUID,
    "before" JSONB,
    "after" JSONB,
    "ip_address" INET,
    "user_agent" TEXT,
    "occurred_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "settings" (
    "key" VARCHAR(80) NOT NULL,
    "value" JSONB NOT NULL,
    "description" VARCHAR(255),
    "updated_by" UUID,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "settings_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "content_pages" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "slug" VARCHAR(120) NOT NULL,
    "locale" VARCHAR(5) NOT NULL DEFAULT 'fr',
    "title" VARCHAR(200) NOT NULL,
    "body_markdown" TEXT NOT NULL,
    "version" VARCHAR(20) NOT NULL,
    "is_published" BOOLEAN NOT NULL DEFAULT false,
    "published_at" TIMESTAMPTZ,
    "updated_by" UUID,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "content_pages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "announcements" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "audience" "announcement_audience" NOT NULL,
    "message" VARCHAR(300) NOT NULL,
    "level" "announcement_level" NOT NULL,
    "link_url" VARCHAR(500),
    "starts_at" TIMESTAMPTZ NOT NULL,
    "ends_at" TIMESTAMPTZ,
    "created_by" UUID NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "announcements_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_phone_key" ON "users"("phone");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "users_google_id_key" ON "users"("google_id");

-- CreateIndex
CREATE INDEX "users_role_status_idx" ON "users"("role", "status");

-- CreateIndex
CREATE UNIQUE INDEX "user_sessions_refresh_token_hash_key" ON "user_sessions"("refresh_token_hash");

-- CreateIndex
CREATE INDEX "user_sessions_user_id_idx" ON "user_sessions"("user_id");

-- CreateIndex
CREATE INDEX "otp_codes_destination_purpose_idx" ON "otp_codes"("destination", "purpose");

-- CreateIndex
CREATE INDEX "otp_codes_user_id_idx" ON "otp_codes"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "push_subscriptions_endpoint_key" ON "push_subscriptions"("endpoint");

-- CreateIndex
CREATE INDEX "push_subscriptions_user_id_idx" ON "push_subscriptions"("user_id");

-- CreateIndex
CREATE INDEX "duty_zones_region_id_idx" ON "duty_zones"("region_id");

-- CreateIndex
CREATE INDEX "duty_zone_communes_commune_id_idx" ON "duty_zone_communes"("commune_id");

-- CreateIndex
CREATE UNIQUE INDEX "pharmacies_slug_key" ON "pharmacies"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "pharmacies_license_number_key" ON "pharmacies"("license_number");

-- CreateIndex
CREATE INDEX "pharmacies_location_idx" ON "pharmacies" USING GIST ("location");

-- CreateIndex
CREATE INDEX "pharmacies_commune_id_idx" ON "pharmacies"("commune_id");

-- CreateIndex
CREATE INDEX "pharmacies_neighborhood_id_idx" ON "pharmacies"("neighborhood_id");

-- CreateIndex
CREATE INDEX "pharmacies_duty_zone_id_idx" ON "pharmacies"("duty_zone_id");

-- CreateIndex
CREATE INDEX "pharmacies_status_idx" ON "pharmacies"("status");

-- CreateIndex
CREATE INDEX "pharmacy_members_user_id_idx" ON "pharmacy_members"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "pharmacy_members_pharmacy_id_user_id_key" ON "pharmacy_members"("pharmacy_id", "user_id");

-- CreateIndex
CREATE UNIQUE INDEX "pharmacy_members_one_active_owner" ON "pharmacy_members"("pharmacy_id") WHERE (member_role = 'owner' AND status = 'active');

-- CreateIndex
CREATE UNIQUE INDEX "pharmacy_invitations_token_hash_key" ON "pharmacy_invitations"("token_hash");

-- CreateIndex
CREATE INDEX "pharmacy_invitations_pharmacy_id_idx" ON "pharmacy_invitations"("pharmacy_id");

-- CreateIndex
CREATE INDEX "pharmacy_documents_pharmacy_id_idx" ON "pharmacy_documents"("pharmacy_id");

-- CreateIndex
CREATE INDEX "pharmacy_documents_status_idx" ON "pharmacy_documents"("status");

-- CreateIndex
CREATE UNIQUE INDEX "pharmacy_photos_pharmacy_id_position_key" ON "pharmacy_photos"("pharmacy_id", "position");

-- CreateIndex
CREATE UNIQUE INDEX "services_code_key" ON "services"("code");

-- CreateIndex
CREATE INDEX "pharmacy_services_service_id_idx" ON "pharmacy_services"("service_id");

-- CreateIndex
CREATE UNIQUE INDEX "payment_methods_code_key" ON "payment_methods"("code");

-- CreateIndex
CREATE INDEX "pharmacy_payment_methods_payment_method_id_idx" ON "pharmacy_payment_methods"("payment_method_id");

-- CreateIndex
CREATE UNIQUE INDEX "opening_hours_pharmacy_id_day_of_week_slot_index_key" ON "opening_hours"("pharmacy_id", "day_of_week", "slot_index");

-- CreateIndex
CREATE INDEX "opening_exceptions_pharmacy_id_start_date_end_date_idx" ON "opening_exceptions"("pharmacy_id", "start_date", "end_date");

-- CreateIndex
CREATE UNIQUE INDEX "public_holidays_country_code_date_key" ON "public_holidays"("country_code", "date");

-- CreateIndex
CREATE INDEX "duty_shifts_starts_at_ends_at_idx" ON "duty_shifts"("starts_at", "ends_at");

-- CreateIndex
CREATE INDEX "duty_shifts_pharmacy_id_idx" ON "duty_shifts"("pharmacy_id");

-- CreateIndex
CREATE UNIQUE INDEX "product_categories_slug_key" ON "product_categories"("slug");

-- CreateIndex
CREATE INDEX "product_categories_parent_id_idx" ON "product_categories"("parent_id");

-- CreateIndex
CREATE UNIQUE INDEX "products_cip_code_key" ON "products"("cip_code");

-- CreateIndex
CREATE UNIQUE INDEX "products_ean_code_key" ON "products"("ean_code");

-- CreateIndex
CREATE INDEX "products_search_vector_idx" ON "products" USING GIN ("search_vector");

-- CreateIndex
CREATE INDEX "products_brand_name_trgm_idx" ON "products" USING GIN ("brand_name" gin_trgm_ops);

-- CreateIndex
CREATE INDEX "products_inn_name_trgm_idx" ON "products" USING GIN ("inn_name" gin_trgm_ops);

-- CreateIndex
CREATE INDEX "products_category_id_idx" ON "products"("category_id");

-- CreateIndex
CREATE INDEX "product_synonyms_term_trgm_idx" ON "product_synonyms" USING GIN ("term" gin_trgm_ops);

-- CreateIndex
CREATE UNIQUE INDEX "product_synonyms_product_id_term_key" ON "product_synonyms"("product_id", "term");

-- CreateIndex
CREATE INDEX "product_suggestions_status_idx" ON "product_suggestions"("status");

-- CreateIndex
CREATE INDEX "pharmacy_products_product_id_availability_confirmed_at_idx" ON "pharmacy_products"("product_id", "availability", "confirmed_at");

-- CreateIndex
CREATE UNIQUE INDEX "pharmacy_products_pharmacy_id_product_id_key" ON "pharmacy_products"("pharmacy_id", "product_id");

-- CreateIndex
CREATE INDEX "availability_history_pharmacy_product_id_changed_at_idx" ON "availability_history"("pharmacy_product_id", "changed_at");

-- CreateIndex
CREATE INDEX "favorites_pharmacy_id_idx" ON "favorites"("pharmacy_id");

-- CreateIndex
CREATE INDEX "reports_pharmacy_id_status_idx" ON "reports"("pharmacy_id", "status");

-- CreateIndex
CREATE INDEX "reports_status_priority_idx" ON "reports"("status", "priority");

-- CreateIndex
CREATE INDEX "search_logs_user_id_created_at_idx" ON "search_logs"("user_id", "created_at");

-- CreateIndex
CREATE INDEX "search_logs_created_at_idx" ON "search_logs"("created_at");

-- CreateIndex
CREATE INDEX "product_alerts_product_id_status_idx" ON "product_alerts"("product_id", "status");

-- CreateIndex
CREATE INDEX "product_alerts_user_id_idx" ON "product_alerts"("user_id");

-- CreateIndex
CREATE INDEX "notifications_user_id_created_at_idx" ON "notifications"("user_id", "created_at");

-- CreateIndex
CREATE INDEX "pharmacy_events_pharmacy_id_occurred_at_idx" ON "pharmacy_events"("pharmacy_id", "occurred_at");

-- CreateIndex
CREATE INDEX "pharmacy_events_occurred_at_idx" ON "pharmacy_events"("occurred_at");

-- CreateIndex
CREATE UNIQUE INDEX "plans_code_key" ON "plans"("code");

-- CreateIndex
CREATE INDEX "subscriptions_pharmacy_id_idx" ON "subscriptions"("pharmacy_id");

-- CreateIndex
CREATE UNIQUE INDEX "subscriptions_one_current_per_pharmacy" ON "subscriptions"("pharmacy_id") WHERE (status IN ('trial', 'active'));

-- CreateIndex
CREATE UNIQUE INDEX "invoices_number_key" ON "invoices"("number");

-- CreateIndex
CREATE INDEX "invoices_subscription_id_idx" ON "invoices"("subscription_id");

-- CreateIndex
CREATE UNIQUE INDEX "payments_provider_reference_key" ON "payments"("provider_reference");

-- CreateIndex
CREATE INDEX "payments_invoice_id_idx" ON "payments"("invoice_id");

-- CreateIndex
CREATE INDEX "reservations_pharmacy_id_status_idx" ON "reservations"("pharmacy_id", "status");

-- CreateIndex
CREATE INDEX "reservations_user_id_idx" ON "reservations"("user_id");

-- CreateIndex
CREATE INDEX "conversations_pharmacy_id_idx" ON "conversations"("pharmacy_id");

-- CreateIndex
CREATE UNIQUE INDEX "conversations_user_id_pharmacy_id_key" ON "conversations"("user_id", "pharmacy_id");

-- CreateIndex
CREATE INDEX "messages_conversation_id_created_at_idx" ON "messages"("conversation_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_logs_entity_type_entity_id_idx" ON "audit_logs"("entity_type", "entity_id");

-- CreateIndex
CREATE INDEX "audit_logs_actor_id_idx" ON "audit_logs"("actor_id");

-- CreateIndex
CREATE INDEX "audit_logs_occurred_at_idx" ON "audit_logs"("occurred_at");

-- CreateIndex
CREATE UNIQUE INDEX "content_pages_slug_locale_key" ON "content_pages"("slug", "locale");

-- CreateIndex
CREATE INDEX "announcements_starts_at_ends_at_idx" ON "announcements"("starts_at", "ends_at");

-- AddForeignKey
ALTER TABLE "users" ADD CONSTRAINT "users_default_neighborhood_id_fkey" FOREIGN KEY ("default_neighborhood_id") REFERENCES "neighborhoods"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_sessions" ADD CONSTRAINT "user_sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "otp_codes" ADD CONSTRAINT "otp_codes_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notification_preferences" ADD CONSTRAINT "notification_preferences_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "push_subscriptions" ADD CONSTRAINT "push_subscriptions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "duty_zones" ADD CONSTRAINT "duty_zones_region_id_fkey" FOREIGN KEY ("region_id") REFERENCES "regions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "duty_zone_communes" ADD CONSTRAINT "duty_zone_communes_duty_zone_id_fkey" FOREIGN KEY ("duty_zone_id") REFERENCES "duty_zones"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "duty_zone_communes" ADD CONSTRAINT "duty_zone_communes_commune_id_fkey" FOREIGN KEY ("commune_id") REFERENCES "communes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacies" ADD CONSTRAINT "pharmacies_verified_by_fkey" FOREIGN KEY ("verified_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacies" ADD CONSTRAINT "pharmacies_neighborhood_id_fkey" FOREIGN KEY ("neighborhood_id") REFERENCES "neighborhoods"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacies" ADD CONSTRAINT "pharmacies_commune_id_fkey" FOREIGN KEY ("commune_id") REFERENCES "communes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacies" ADD CONSTRAINT "pharmacies_duty_zone_id_fkey" FOREIGN KEY ("duty_zone_id") REFERENCES "duty_zones"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_members" ADD CONSTRAINT "pharmacy_members_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_members" ADD CONSTRAINT "pharmacy_members_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_members" ADD CONSTRAINT "pharmacy_members_invited_by_fkey" FOREIGN KEY ("invited_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_invitations" ADD CONSTRAINT "pharmacy_invitations_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_invitations" ADD CONSTRAINT "pharmacy_invitations_invited_by_fkey" FOREIGN KEY ("invited_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_invitations" ADD CONSTRAINT "pharmacy_invitations_accepted_by_fkey" FOREIGN KEY ("accepted_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_documents" ADD CONSTRAINT "pharmacy_documents_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_documents" ADD CONSTRAINT "pharmacy_documents_uploaded_by_fkey" FOREIGN KEY ("uploaded_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_documents" ADD CONSTRAINT "pharmacy_documents_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_photos" ADD CONSTRAINT "pharmacy_photos_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_services" ADD CONSTRAINT "pharmacy_services_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_services" ADD CONSTRAINT "pharmacy_services_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "services"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_payment_methods" ADD CONSTRAINT "pharmacy_payment_methods_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_payment_methods" ADD CONSTRAINT "pharmacy_payment_methods_payment_method_id_fkey" FOREIGN KEY ("payment_method_id") REFERENCES "payment_methods"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "opening_hours" ADD CONSTRAINT "opening_hours_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "opening_exceptions" ADD CONSTRAINT "opening_exceptions_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "opening_exceptions" ADD CONSTRAINT "opening_exceptions_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "duty_shifts" ADD CONSTRAINT "duty_shifts_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "duty_shifts" ADD CONSTRAINT "duty_shifts_duty_zone_id_fkey" FOREIGN KEY ("duty_zone_id") REFERENCES "duty_zones"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "duty_shifts" ADD CONSTRAINT "duty_shifts_declared_by_fkey" FOREIGN KEY ("declared_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "duty_shifts" ADD CONSTRAINT "duty_shifts_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "duty_shifts" ADD CONSTRAINT "duty_shifts_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "pharmacy_documents"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_categories" ADD CONSTRAINT "product_categories_parent_id_fkey" FOREIGN KEY ("parent_id") REFERENCES "product_categories"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "products_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "product_categories"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "products_merged_into_id_fkey" FOREIGN KEY ("merged_into_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_synonyms" ADD CONSTRAINT "product_synonyms_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_suggestions" ADD CONSTRAINT "product_suggestions_suggested_by_fkey" FOREIGN KEY ("suggested_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_suggestions" ADD CONSTRAINT "product_suggestions_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_suggestions" ADD CONSTRAINT "product_suggestions_resulting_product_id_fkey" FOREIGN KEY ("resulting_product_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_suggestions" ADD CONSTRAINT "product_suggestions_reviewed_by_fkey" FOREIGN KEY ("reviewed_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_products" ADD CONSTRAINT "pharmacy_products_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_products" ADD CONSTRAINT "pharmacy_products_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_products" ADD CONSTRAINT "pharmacy_products_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "availability_history" ADD CONSTRAINT "availability_history_pharmacy_product_id_fkey" FOREIGN KEY ("pharmacy_product_id") REFERENCES "pharmacy_products"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "availability_history" ADD CONSTRAINT "availability_history_changed_by_fkey" FOREIGN KEY ("changed_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "favorites" ADD CONSTRAINT "favorites_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "favorites" ADD CONSTRAINT "favorites_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_reporter_id_fkey" FOREIGN KEY ("reporter_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_handled_by_fkey" FOREIGN KEY ("handled_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "search_logs" ADD CONSTRAINT "search_logs_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "search_logs" ADD CONSTRAINT "search_logs_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_alerts" ADD CONSTRAINT "product_alerts_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_alerts" ADD CONSTRAINT "product_alerts_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_events" ADD CONSTRAINT "pharmacy_events_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_events" ADD CONSTRAINT "pharmacy_events_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_events" ADD CONSTRAINT "pharmacy_events_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pharmacy_daily_stats" ADD CONSTRAINT "pharmacy_daily_stats_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "subscriptions" ADD CONSTRAINT "subscriptions_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "subscriptions" ADD CONSTRAINT "subscriptions_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "plans"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "subscriptions" ADD CONSTRAINT "subscriptions_activated_by_fkey" FOREIGN KEY ("activated_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "invoices" ADD CONSTRAINT "invoices_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "subscriptions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_invoice_id_fkey" FOREIGN KEY ("invoice_id") REFERENCES "invoices"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reservations" ADD CONSTRAINT "reservations_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reservations" ADD CONSTRAINT "reservations_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reservations" ADD CONSTRAINT "reservations_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reservations" ADD CONSTRAINT "reservations_responded_by_fkey" FOREIGN KEY ("responded_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "conversations" ADD CONSTRAINT "conversations_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "conversations" ADD CONSTRAINT "conversations_pharmacy_id_fkey" FOREIGN KEY ("pharmacy_id") REFERENCES "pharmacies"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "conversations" ADD CONSTRAINT "conversations_reservation_id_fkey" FOREIGN KEY ("reservation_id") REFERENCES "reservations"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "messages" ADD CONSTRAINT "messages_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "conversations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "messages" ADD CONSTRAINT "messages_sender_id_fkey" FOREIGN KEY ("sender_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "settings" ADD CONSTRAINT "settings_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "content_pages" ADD CONSTRAINT "content_pages_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "announcements" ADD CONSTRAINT "announcements_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- ===========================================================================
-- Ajouts manuels : ce que Prisma ne sait pas décrire (ignoré par ses comparaisons)
-- ===========================================================================

-- users : au moins un moyen de contact ; e-mail obligatoire hors patients ;
-- admin_level réservé aux admins.
ALTER TABLE "users"
  ADD CONSTRAINT "users_contact_check" CHECK (phone IS NOT NULL OR email IS NOT NULL),
  ADD CONSTRAINT "users_email_required_check" CHECK (role = 'patient' OR email IS NOT NULL),
  ADD CONSTRAINT "users_admin_level_check" CHECK (admin_level IS NULL OR role = 'admin'),
  ADD CONSTRAINT "users_radius_check" CHECK (default_radius_km BETWEEN 1 AND 50);

ALTER TABLE "otp_codes"
  ADD CONSTRAINT "otp_codes_attempts_check" CHECK (attempts BETWEEN 0 AND 5);

ALTER TABLE "pharmacies"
  ADD CONSTRAINT "pharmacies_freshness_check" CHECK (freshness_score IS NULL OR freshness_score BETWEEN 0 AND 100),
  ADD CONSTRAINT "pharmacies_completeness_check" CHECK (profile_completeness BETWEEN 0 AND 100);

ALTER TABLE "pharmacy_documents"
  ADD CONSTRAINT "pharmacy_documents_size_check" CHECK (size_bytes > 0 AND size_bytes <= 5242880);

ALTER TABLE "pharmacy_photos"
  ADD CONSTRAINT "pharmacy_photos_position_check" CHECK (position BETWEEN 1 AND 5);

ALTER TABLE "opening_hours"
  ADD CONSTRAINT "opening_hours_day_check" CHECK (day_of_week BETWEEN 1 AND 7),
  ADD CONSTRAINT "opening_hours_slot_check" CHECK (slot_index BETWEEN 1 AND 3);

ALTER TABLE "opening_exceptions"
  ADD CONSTRAINT "opening_exceptions_dates_check" CHECK (end_date >= start_date),
  ADD CONSTRAINT "opening_exceptions_slots_check" CHECK (type = 'closed' OR slots IS NOT NULL);

ALTER TABLE "duty_shifts"
  ADD CONSTRAINT "duty_shifts_range_check" CHECK (ends_at > starts_at);

-- Gardes en cours : recherche par chevauchement de plage (&&, @>).
CREATE INDEX "duty_shifts_period_gist_idx" ON "duty_shifts"
  USING GIST (tstzrange(starts_at, ends_at, '[)'));

ALTER TABLE "reports"
  ADD CONSTRAINT "reports_product_check" CHECK (reason <> 'wrong_availability' OR product_id IS NOT NULL);

ALTER TABLE "product_alerts"
  ADD CONSTRAINT "product_alerts_radius_check" CHECK (radius_km BETWEEN 1 AND 50);

ALTER TABLE "reservations"
  ADD CONSTRAINT "reservations_quantity_check" CHECK (quantity > 0);

ALTER TABLE "messages"
  ADD CONSTRAINT "messages_body_length_check" CHECK (char_length(body) <= 1000);

ALTER TABLE "invoices"
  ADD CONSTRAINT "invoices_period_check" CHECK (period_end >= period_start);

-- products.search_vector : nom commercial + DCI (poids A) + synonymes (poids B).
-- Une colonne générée ne peut pas lire product_synonyms : déclencheurs.
CREATE FUNCTION products_compute_search_vector() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  NEW.search_vector :=
    setweight(to_tsvector('simple', coalesce(NEW.brand_name, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(NEW.inn_name, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(
      (SELECT string_agg(term, ' ') FROM product_synonyms WHERE product_id = NEW.id), ''
    )), 'B');
  RETURN NEW;
END;
$$;

CREATE TRIGGER products_search_vector_trg
  BEFORE INSERT OR UPDATE OF brand_name, inn_name, search_vector ON "products"
  FOR EACH ROW EXECUTE FUNCTION products_compute_search_vector();

-- Un synonyme modifié recalcule le vecteur du produit (UPDATE de search_vector
-- => le déclencheur ci-dessus recalcule la valeur).
CREATE FUNCTION product_synonyms_refresh_product() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP IN ('UPDATE', 'DELETE') THEN
    UPDATE products SET search_vector = NULL WHERE id = OLD.product_id;
  END IF;
  IF TG_OP IN ('INSERT', 'UPDATE') THEN
    UPDATE products SET search_vector = NULL WHERE id = NEW.product_id;
  END IF;
  RETURN NULL;
END;
$$;

CREATE TRIGGER product_synonyms_refresh_trg
  AFTER INSERT OR UPDATE OR DELETE ON "product_synonyms"
  FOR EACH ROW EXECUTE FUNCTION product_synonyms_refresh_product();
