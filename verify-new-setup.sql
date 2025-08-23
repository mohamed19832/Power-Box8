-- =====================================================
-- UNIFIED BACKEND VERIFICATION SCRIPT
-- Run this after setting up backend.sql to verify everything works
-- =====================================================

-- 1. Check all required tables exist
SELECT 
    'TABLE VERIFICATION' as check_type,
    table_name,
    CASE
        WHEN record_count > 0 THEN '✅ HAS DATA'
        ELSE '❌ NO DATA'
    END as status,
    record_count
FROM (
    SELECT 'hero_section' as table_name, COUNT(*) as record_count FROM hero_section
    UNION ALL
    SELECT 'why_choose_section', COUNT(*) FROM why_choose_section
    UNION ALL
    SELECT 'trust_section', COUNT(*) FROM trust_section
    UNION ALL
    SELECT 'product_gallery', COUNT(*) FROM product_gallery
    UNION ALL
    SELECT 'offer_pricing', COUNT(*) FROM offer_pricing
    UNION ALL
    SELECT 'customer_reviews', COUNT(*) FROM customer_reviews
    UNION ALL
    SELECT 'seo_settings', COUNT(*) FROM seo_settings
    UNION ALL
    SELECT 'footer', COUNT(*) FROM footer
    UNION ALL
    SELECT 'popups', COUNT(*) FROM popups
) as verification_data
ORDER BY table_name;

-- 2. Verify storage bucket configuration
SELECT
    'STORAGE VERIFICATION' as check_type,
    name as bucket_name,
    CASE
        WHEN public = true THEN '✅ PUBLIC ACCESS'
        ELSE '❌ NOT PUBLIC'
    END as public_status,
    CASE
        WHEN file_size_limit >= 10485760 THEN '✅ 10MB+ LIMIT'
        ELSE '❌ LIMIT TOO LOW: ' || file_size_limit
    END as size_limit_status,
    array_length(allowed_mime_types, 1) as mime_types_count
FROM storage.buckets
WHERE id = 'media_assets';

-- 3. Check RLS policies are properly configured
SELECT
    'RLS POLICIES VERIFICATION' as check_type,
    schemaname,
    tablename,
    policyname,
    CASE
        WHEN cmd = 'SELECT' AND permissive = 'PERMISSIVE' THEN '✅ PUBLIC READ'
        WHEN cmd = 'ALL' AND qual LIKE '%authenticated%' THEN '✅ AUTH WRITE'
        WHEN cmd = 'ALL' AND qual LIKE '%service_role%' THEN '✅ SERVICE ACCESS'
        ELSE '⚠️ OTHER: ' || cmd
    END as policy_type
FROM pg_policies 
WHERE tablename IN ('hero_section', 'why_choose_section', 'trust_section', 
                   'product_gallery', 'offer_pricing', 'customer_reviews',
                   'seo_settings', 'footer', 'popups')
ORDER BY tablename, policyname;

-- 4. Sample data verification for key tables
SELECT 
    'HERO SECTION SAMPLE' as check_type,
    headline,
    price,
    rating,
    array_length(features, 1) as features_count
FROM hero_section
LIMIT 1;

SELECT 
    'CUSTOMER REVIEWS SAMPLE' as check_type,
    section_title,
    overall_rating,
    total_reviews,
    jsonb_array_length(reviews) as reviews_count
FROM customer_reviews
LIMIT 1;

SELECT 
    'WHY CHOOSE SAMPLE' as check_type,
    section_title,
    jsonb_array_length(features) as features_count
FROM why_choose_section
LIMIT 1;

-- 5. Check updated_at triggers are working
SELECT 
    'TRIGGER VERIFICATION' as check_type,
    trigger_name,
    event_manipulation,
    action_timing,
    action_statement
FROM information_schema.triggers 
WHERE trigger_name LIKE '%updated_at%'
AND event_object_table IN ('hero_section', 'customer_reviews', 'offer_pricing')
ORDER BY event_object_table;

-- 6. Verify JSONB structure in key tables
SELECT 
    'JSONB STRUCTURE CHECK' as check_type,
    'features from why_choose_section' as field,
    jsonb_typeof(features) as data_type,
    CASE 
        WHEN jsonb_typeof(features) = 'array' THEN '✅ CORRECT ARRAY'
        ELSE '❌ WRONG TYPE'
    END as validation
FROM why_choose_section
LIMIT 1;

SELECT 
    'JSONB STRUCTURE CHECK' as check_type,
    'reviews from customer_reviews' as field,
    jsonb_typeof(reviews) as data_type,
    CASE 
        WHEN jsonb_typeof(reviews) = 'array' THEN '✅ CORRECT ARRAY'
        ELSE '❌ WRONG TYPE'
    END as validation
FROM customer_reviews
LIMIT 1;

-- 7. Final health check summary
SELECT 
    'SETUP HEALTH SUMMARY' as check_type,
    COUNT(*) as total_tables,
    SUM(CASE WHEN table_rows > 0 THEN 1 ELSE 0 END) as tables_with_data,
    CASE 
        WHEN COUNT(*) = 9 AND SUM(CASE WHEN table_rows > 0 THEN 1 ELSE 0 END) = 9 
        THEN '🎉 ALL SYSTEMS GO!'
        ELSE '⚠️ NEEDS ATTENTION'
    END as overall_status
FROM (
    SELECT 'hero_section' as table_name, COUNT(*) as table_rows FROM hero_section
    UNION ALL SELECT 'why_choose_section', COUNT(*) FROM why_choose_section
    UNION ALL SELECT 'trust_section', COUNT(*) FROM trust_section
    UNION ALL SELECT 'product_gallery', COUNT(*) FROM product_gallery
    UNION ALL SELECT 'offer_pricing', COUNT(*) FROM offer_pricing
    UNION ALL SELECT 'customer_reviews', COUNT(*) FROM customer_reviews
    UNION ALL SELECT 'seo_settings', COUNT(*) FROM seo_settings
    UNION ALL SELECT 'footer', COUNT(*) FROM footer
    UNION ALL SELECT 'popups', COUNT(*) FROM popups
) as table_data;

-- 8. Quick test query for frontend compatibility
SELECT 
    'FRONTEND COMPATIBILITY TEST' as check_type,
    h.headline,
    h.price,
    c.overall_rating,
    w.section_title as why_choose_title
FROM hero_section h
CROSS JOIN customer_reviews c
CROSS JOIN why_choose_section w
LIMIT 1;

-- =====================================================
-- EXPECTED RESULTS:
-- 
-- ✅ 9 tables with data
-- ✅ media_assets bucket with public access and 10MB+ limit
-- ✅ RLS policies for public read, authenticated write
-- ✅ JSONB arrays properly structured
-- ✅ Triggers working for updated_at columns
-- ✅ Sample data accessible for frontend
-- 
-- If any checks fail, review the backend.sql setup
-- =====================================================
