-- =====================================================
-- LANDING PAGE DATABASE SETUP FOR SUPABASE
-- Generated from landing_page.json
-- =====================================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- 1. HERO SECTION
-- =====================================================
CREATE TABLE IF NOT EXISTS hero_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    headline TEXT NOT NULL DEFAULT '',
    description TEXT DEFAULT '',
    background_image TEXT DEFAULT 'https://mycdn.com/default.jpg',
    primary_cta_text TEXT DEFAULT 'Get Started',
    primary_cta_link TEXT DEFAULT '#',
    secondary_cta_text TEXT DEFAULT 'Learn More',
    secondary_cta_link TEXT DEFAULT '#',
    price DECIMAL(10,2) DEFAULT 0.00,
    original_price DECIMAL(10,2) DEFAULT 0.00,
    rating DECIMAL(3,2) DEFAULT 0.00,
    reviews_count INTEGER DEFAULT 0,
    features JSONB DEFAULT '[]'::jsonb,
    delivery_text TEXT DEFAULT '',
    urgency_text TEXT DEFAULT '',
    image_description TEXT DEFAULT '',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 2. WHY CHOOSE SECTION
-- =====================================================
CREATE TABLE IF NOT EXISTS why_choose_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'Why Choose Us?',
    features JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 3. TRUST SECTION
-- =====================================================
CREATE TABLE IF NOT EXISTS trust_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'Why Trust Us',
    trust_elements JSONB NOT NULL DEFAULT '[]'::jsonb,
    guarantees JSONB DEFAULT '[]'::jsonb,
    certifications JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 4. PRODUCT GALLERY
-- =====================================================
CREATE TABLE IF NOT EXISTS product_gallery (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'Product Gallery',
    description TEXT DEFAULT '',
    images JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 5. OFFER PRICING
-- =====================================================
CREATE TABLE IF NOT EXISTS offer_pricing (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'Special Offer',
    subtitle TEXT DEFAULT '',
    current_price DECIMAL(10,2) DEFAULT 0.00,
    original_price DECIMAL(10,2) DEFAULT 0.00,
    discount_percentage INTEGER DEFAULT 0,
    offer_image TEXT DEFAULT 'https://mycdn.com/default.jpg',
    features JSONB DEFAULT '[]'::jsonb,
    cta_text TEXT DEFAULT 'Order Now',
    cta_link TEXT DEFAULT '#',
    trust_badges JSONB DEFAULT '[]'::jsonb,
    pieces_count TEXT DEFAULT '',
    pieces_description TEXT DEFAULT '',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 6. CUSTOMER REVIEWS
-- =====================================================
CREATE TABLE IF NOT EXISTS customer_reviews (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'What Our Customers Say',
    subtitle TEXT DEFAULT '',
    overall_rating DECIMAL(3,2) DEFAULT 0.00,
    total_reviews INTEGER DEFAULT 0,
    reviews JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 7. SEO SETTINGS
-- =====================================================
CREATE TABLE IF NOT EXISTS seo_settings (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    meta_title TEXT NOT NULL DEFAULT '',
    meta_description TEXT DEFAULT '',
    meta_keywords TEXT DEFAULT '',
    og_title TEXT DEFAULT '',
    og_description TEXT DEFAULT '',
    og_image TEXT DEFAULT 'https://mycdn.com/default.jpg',
    og_url TEXT DEFAULT '',
    twitter_card TEXT DEFAULT 'summary_large_image',
    twitter_title TEXT DEFAULT '',
    twitter_description TEXT DEFAULT '',
    twitter_image TEXT DEFAULT 'https://mycdn.com/default.jpg',
    canonical_url TEXT DEFAULT '',
    robots TEXT DEFAULT 'index, follow',
    schema_markup JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 8. FOOTER
-- =====================================================
CREATE TABLE IF NOT EXISTS footer (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    copyright_text TEXT DEFAULT '',
    social_links JSONB DEFAULT '[]'::jsonb,
    footer_links JSONB DEFAULT '[]'::jsonb,
    newsletter_text TEXT DEFAULT 'Subscribe to our newsletter',
    newsletter_placeholder TEXT DEFAULT 'Enter your email',
    contact_info JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 9. POPUPS
-- =====================================================
CREATE TABLE IF NOT EXISTS popups (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    popup_type VARCHAR(50) NOT NULL DEFAULT 'product_popup',
    title TEXT NOT NULL DEFAULT '',
    subtitle TEXT DEFAULT '',
    content JSONB NOT NULL DEFAULT '{}'::jsonb,
    is_active BOOLEAN DEFAULT true,
    display_settings JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 10. ENABLE ROW LEVEL SECURITY
-- =====================================================
ALTER TABLE hero_section ENABLE ROW LEVEL SECURITY;
ALTER TABLE why_choose_section ENABLE ROW LEVEL SECURITY;
ALTER TABLE trust_section ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_gallery ENABLE ROW LEVEL SECURITY;
ALTER TABLE offer_pricing ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE seo_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE footer ENABLE ROW LEVEL SECURITY;
ALTER TABLE popups ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- 11. CREATE RLS POLICIES
-- =====================================================

-- Drop any existing policies first
DO $$ 
BEGIN
    -- Hero Section Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON hero_section;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON hero_section;
    
    -- Why Choose Section Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON why_choose_section;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON why_choose_section;
    
    -- Trust Section Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON trust_section;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON trust_section;
    
    -- Product Gallery Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON product_gallery;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON product_gallery;
    
    -- Offer Pricing Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON offer_pricing;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON offer_pricing;
    
    -- Customer Reviews Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON customer_reviews;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON customer_reviews;
    
    -- SEO Settings Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON seo_settings;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON seo_settings;
    
    -- Footer Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON footer;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON footer;
    
    -- Popups Policies
    DROP POLICY IF EXISTS "Allow read access for all users" ON popups;
    DROP POLICY IF EXISTS "Allow write access for authenticated users" ON popups;
END $$;

-- Create RLS Policies for all tables
-- Pattern: Public read, Authenticated write

-- Hero Section
CREATE POLICY "Allow read access for all users" ON hero_section FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON hero_section FOR ALL USING (auth.role() = 'authenticated');

-- Why Choose Section
CREATE POLICY "Allow read access for all users" ON why_choose_section FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON why_choose_section FOR ALL USING (auth.role() = 'authenticated');

-- Trust Section
CREATE POLICY "Allow read access for all users" ON trust_section FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON trust_section FOR ALL USING (auth.role() = 'authenticated');

-- Product Gallery
CREATE POLICY "Allow read access for all users" ON product_gallery FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON product_gallery FOR ALL USING (auth.role() = 'authenticated');

-- Offer Pricing
CREATE POLICY "Allow read access for all users" ON offer_pricing FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON offer_pricing FOR ALL USING (auth.role() = 'authenticated');

-- Customer Reviews
CREATE POLICY "Allow read access for all users" ON customer_reviews FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON customer_reviews FOR ALL USING (auth.role() = 'authenticated');

-- SEO Settings
CREATE POLICY "Allow read access for all users" ON seo_settings FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON seo_settings FOR ALL USING (auth.role() = 'authenticated');

-- Footer
CREATE POLICY "Allow read access for all users" ON footer FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON footer FOR ALL USING (auth.role() = 'authenticated');

-- Popups
CREATE POLICY "Allow read access for all users" ON popups FOR SELECT USING (true);
CREATE POLICY "Allow write access for authenticated users" ON popups FOR ALL USING (auth.role() = 'authenticated');

-- =====================================================
-- 12. CREATE UPDATE TRIGGERS
-- =====================================================

-- Function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create update triggers for all tables
CREATE TRIGGER update_hero_section_updated_at 
    BEFORE UPDATE ON hero_section 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

CREATE TRIGGER update_why_choose_section_updated_at 
    BEFORE UPDATE ON why_choose_section 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

CREATE TRIGGER update_trust_section_updated_at 
    BEFORE UPDATE ON trust_section 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

CREATE TRIGGER update_product_gallery_updated_at 
    BEFORE UPDATE ON product_gallery 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

CREATE TRIGGER update_offer_pricing_updated_at 
    BEFORE UPDATE ON offer_pricing 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

CREATE TRIGGER update_customer_reviews_updated_at 
    BEFORE UPDATE ON customer_reviews 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

CREATE TRIGGER update_seo_settings_updated_at 
    BEFORE UPDATE ON seo_settings 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

CREATE TRIGGER update_footer_updated_at 
    BEFORE UPDATE ON footer 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

CREATE TRIGGER update_popups_updated_at 
    BEFORE UPDATE ON popups 
    FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

-- =====================================================
-- 13. INSERT SAMPLE DATA FROM JSON
-- =====================================================

-- 13.1 Hero Section Data
INSERT INTO hero_section (
    headline,
    description,
    background_image,
    primary_cta_text,
    primary_cta_link,
    secondary_cta_text,
    secondary_cta_link,
    price,
    original_price,
    rating,
    reviews_count,
    features,
    delivery_text,
    urgency_text,
    image_description
) VALUES (
    'Nutritious Snack Box with Breakfast Bars and Delicious Chips | Gift A Snack (42 Count)',
    'Get your 42-count nutritious snack box with breakfast bars and delicious chips. Perfect for gifting, office sharing, or personal enjoyment.',
    'https://mycdn.com/default.jpg',
    '★ View Product Details 🛒',
    'https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419',
    'Learn More About This Product ★',
    '#features',
    31.95,
    42.99,
    4.6,
    23,
    '["Fresh & high-quality snacks", "Walmart+ offer eligible"]'::jsonb,
    'Fast & reliable delivery',
    'Limited stock available',
    'Green box with ''42 COUNT'', assorted snacks like Fiber One, Black Forest, Organic Gummy Bears, Chewy Granola, Nature Valley, Nutri-Grain, Rice Krispies'
) ON CONFLICT DO NOTHING;

-- 13.2 Why Choose Section Data
INSERT INTO why_choose_section (
    section_title,
    features
) VALUES (
    'Why Choose Our Nutritious Snack Box?',
    '[
        {
            "title": "Variety of Snacks",
            "description": "Perfect mix of breakfast bars and savory snacks for any time of day",
            "image": "https://mycdn.com/default.jpg",
            "icon": "Package",
            "color": "blue"
        },
        {
            "title": "High-End Packaging",
            "description": "Attractive and professional packaging that makes a great impression",
            "image": "https://mycdn.com/default.jpg",
            "icon": "Gift",
            "color": "purple"
        },
        {
            "title": "Grab-and-Go Convenience",
            "description": "Individually packaged snacks perfect for busy lifestyles",
            "image": "https://mycdn.com/default.jpg",
            "icon": "Zap",
            "color": "green"
        },
        {
            "title": "Suitable for All Ages",
            "description": "Perfect for adults, teens, and college students alike",
            "image": "https://mycdn.com/default.jpg",
            "icon": "Users",
            "color": "orange"
        },
        {
            "title": "Heartwarming Greeting Card",
            "description": "Comes with a special greeting card to show you care",
            "image": "https://mycdn.com/default.jpg",
            "icon": "Heart",
            "color": "red"
        },
        {
            "title": "42 Count Value",
            "description": "Generous quantity ensuring lasting satisfaction and value",
            "image": "https://mycdn.com/default.jpg",
            "icon": "BadgeCheck",
            "color": "indigo"
        }
    ]'::jsonb
) ON CONFLICT DO NOTHING;

-- 13.3 Trust Section Data
INSERT INTO trust_section (
    section_title,
    trust_elements,
    guarantees
) VALUES (
    'Why Trust Us',
    '[
        {
            "title": "Walmart",
            "subtitle": "Official Walmart Seller",
            "description": "Secure checkout and fast delivery",
            "icon": "Store"
        },
        {
            "title": "Pro Seller",
            "description": "★★★★★ from 570 reviews",
            "rating": 5.0,
            "reviews_count": 570,
            "icon": "Star"
        }
    ]'::jsonb,
    '[
        {
            "title": "Free 90-Day Returns",
            "description": "Shop with confidence - easy returns",
            "icon": "Shield"
        }
    ]'::jsonb
) ON CONFLICT DO NOTHING;

-- 13.4 Product Gallery Data
INSERT INTO product_gallery (
    section_title,
    description,
    images
) VALUES (
    'See What''s Inside Your Box',
    'Explore our carefully curated collection of nutritious snacks',
    '[
        {
            "url": "https://mycdn.com/default.jpg",
            "title": "Complete Collection",
            "alt": "Assortment of snacks including Chewy Granola Bars, Organic Gummy Bears, Nature Valley Treats",
            "caption": "Complete Collection"
        },
        {
            "url": "https://mycdn.com/default.jpg",
            "title": "Inside View",
            "alt": "Open box showing snacks like Corn Nuts, Welch''s, Hi-Chew",
            "caption": "Inside View"
        },
        {
            "url": "https://mycdn.com/default.jpg",
            "title": "Beautiful Packaging",
            "alt": "Pink patterned packaging with Gift-a-snack branding",
            "caption": "Beautiful Packaging"
        }
    ]'::jsonb
) ON CONFLICT DO NOTHING;

-- 13.5 Offer Pricing Data
INSERT INTO offer_pricing (
    section_title,
    subtitle,
    current_price,
    original_price,
    discount_percentage,
    offer_image,
    features,
    cta_text,
    cta_link,
    trust_badges,
    pieces_count,
    pieces_description
) VALUES (
    'Ready to Fuel Your Day?',
    'Get your 42-count nutritious snack box today!',
    31.95,
    42.99,
    25,
    'https://mycdn.com/default.jpg',
    '[
        "Ultimate snack experience in a beautifully designed high-end packaging box",
        "Packed with a variety of breakfast bars and savory snacks for daily energy",
        "Individually packaged snacks for convenient grab-and-go options",
        "Ideal for adults, teens, and college students alike",
        "Arrives with a heartwarming greeting card for a personal touch"
    ]'::jsonb,
    '★ Buy Now on Walmart 🛒',
    'https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419',
    '[
        {"icon": "Shield", "text": "Secure Payment"},
        {"icon": "Truck", "text": "Fast Shipping"},
        {"icon": "BadgeCheck", "text": "Satisfaction Guaranteed"}
    ]'::jsonb,
    '42 Items',
    'Perfect variety for extended enjoyment'
) ON CONFLICT DO NOTHING;

-- 13.6 Customer Reviews Data
INSERT INTO customer_reviews (
    section_title,
    subtitle,
    overall_rating,
    total_reviews,
    reviews
) VALUES (
    'What Our Customers Say',
    'Join thousands of satisfied customers who love our nutritious snack boxes',
    4.6,
    6,
    '[
        {
            "name": "Sarah M.",
            "rating": 5,
            "comment": "Amazing variety! Perfect for our office team. Everyone loved the selection of snacks.",
            "date": "2 weeks ago",
            "verified": true,
            "image": "https://mycdn.com/default.jpg",
            "location": "New York, NY"
        },
        {
            "name": "Mike D.",
            "rating": 5,
            "comment": "Great gift idea! Sent this to my college son and he was thrilled with all the different snacks.",
            "date": "1 month ago",
            "verified": true,
            "image": "https://mycdn.com/default.jpg",
            "location": "California, CA"
        },
        {
            "name": "Lisa K.",
            "rating": 5,
            "comment": "Good quality snacks and fast delivery. Would definitely order again.",
            "date": "3 weeks ago",
            "verified": true,
            "image": "https://mycdn.com/default.jpg",
            "location": "Texas, TX"
        },
        {
            "name": "James T.",
            "rating": 5,
            "comment": "Excellent quality and presentation. The packaging is beautiful and the snacks are fresh and delicious.",
            "date": "1 week ago",
            "verified": true,
            "image": "https://mycdn.com/default.jpg",
            "location": "Florida, FL"
        },
        {
            "name": "Emily R.",
            "rating": 5,
            "comment": "Perfect for our company break room! Everyone keeps asking where we got these amazing snacks.",
            "date": "5 days ago",
            "verified": true,
            "image": "https://mycdn.com/default.jpg",
            "location": "Illinois, IL"
        },
        {
            "name": "David C.",
            "rating": 5,
            "comment": "Great variety and fast shipping. My kids love the breakfast bars and I enjoy the healthier options.",
            "date": "4 days ago",
            "verified": true,
            "image": "https://mycdn.com/default.jpg",
            "location": "Washington, WA"
        }
    ]'::jsonb
) ON CONFLICT DO NOTHING;

-- 13.7 SEO Settings Data
INSERT INTO seo_settings (
    meta_title,
    meta_description,
    meta_keywords,
    og_title,
    og_description,
    og_image,
    twitter_title,
    twitter_description,
    twitter_image,
    schema_markup
) VALUES (
    'Nutritious Snack Box with Breakfast Bars and Delicious Chips | Gift A Snack (42 Count)',
    'Get your 42-count nutritious snack box with breakfast bars and delicious chips. Perfect for gifting, office sharing, or personal enjoyment. Fast delivery, high-quality snacks.',
    'snack box, breakfast bars, healthy snacks, gift box, nutritious snacks, office snacks, 42 count, delicious chips',
    'Nutritious Snack Box - 42 Premium Snacks | Gift A Snack',
    'Amazing variety of snacks! Perfect for office teams, college students, and gifts. Fresh & high-quality snacks with fast delivery.',
    'https://mycdn.com/default.jpg',
    'Nutritious Snack Box - 42 Premium Snacks',
    'Amazing variety of snacks! Perfect for office teams, college students, and gifts.',
    'https://mycdn.com/default.jpg',
    '{
        "@context": "https://schema.org/",
        "@type": "Product",
        "name": "Nutritious Snack Box with Breakfast Bars and Delicious Chips",
        "brand": {"@type": "Brand", "name": "Gift-A-Snack"},
        "description": "42-count nutritious snack box with breakfast bars and delicious chips",
        "sku": "GAS-42-NUTRITIOUS",
        "aggregateRating": {
            "@type": "AggregateRating",
            "ratingValue": "4.6",
            "reviewCount": "23"
        },
        "offers": {
            "@type": "Offer",
            "priceCurrency": "USD",
            "price": "31.95",
            "availability": "https://schema.org/InStock"
        }
    }'::jsonb
) ON CONFLICT DO NOTHING;

-- 13.8 Footer Data
INSERT INTO footer (
    copyright_text,
    social_links,
    footer_links,
    newsletter_text,
    newsletter_placeholder,
    contact_info
) VALUES (
    '© 2024 Gift A Snack. All rights reserved.',
    '[
        {"name": "Facebook", "url": "https://facebook.com", "icon": "Facebook", "platform": "Facebook"},
        {"name": "Instagram", "url": "https://instagram.com", "icon": "Instagram", "platform": "Instagram"},
        {"name": "Twitter", "url": "https://twitter.com", "icon": "Twitter", "platform": "Twitter"},
        {"name": "YouTube", "url": "https://youtube.com", "icon": "Youtube", "platform": "YouTube"},
        {"name": "TikTok", "url": "https://tiktok.com", "icon": "TikTok", "platform": "TikTok"}
    ]'::jsonb,
    '[
        {"title": "About", "url": "/about"},
        {"title": "Contact", "url": "/contact"},
        {"title": "Privacy Policy", "url": "/privacy"},
        {"title": "Terms of Service", "url": "/terms"}
    ]'::jsonb,
    'Follow Us',
    'Enter your email address',
    '{
        "email": "support@giftasnack.com",
        "phone": "+1 (555) 123-4567",
        "address": "123 Snack Street, Food City, FC 12345"
    }'::jsonb
) ON CONFLICT DO NOTHING;

-- 13.9 Popups Data
INSERT INTO popups (popup_type, title, subtitle, content, is_active, display_settings) VALUES 
('product_popup', 'Nutritious Snack Box with Breakfast Bars and Delicious Chips | Gift A Snack (42 Count)', 'View detailed product information, pricing, and purchase options for this 42-piece snack collection.', '{
    "product_name": "Nutritious Snack Box - Gift A Snack",
    "rating": "4.6 ⭐ (23 reviews)",
    "price": "$42.99 $31.95",
    "save": "Save $11.04",
    "features": ["Fresh & high-quality snacks", "Walmart+ offer eligible"],
    "pieces_count": "42 Items",
    "pieces_description": "Perfect variety for extended enjoyment",
    "more_details": [
        "Ultimate snack experience in a beautifully designed high-end packaging box",
        "Packed with a variety of breakfast bars and savory snacks for daily energy",
        "Individually packaged snacks for convenient grab-and-go options",
        "Ideal for adults, teens, and college students alike",
        "Arrives with a heartwarming greeting card for a personal touch"
    ],
    "image_url": "https://mycdn.com/default.jpg",
    "image_description": "Green box with 42 COUNT, assorted snacks",
    "buttons": [
        {
            "text": "★ Buy Now on Walmart 🛒",
            "action": "external",
            "url": "https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419"
        },
        {
            "text": "Continue Browsing ★",
            "action": "close"
        }
    ]
}', true, '{
    "trigger": "button_click",
    "modal_size": "large"
}'),
('exit_intent', 'Stay Updated', 'Subscribe now to be the first to know about our upcoming exclusive offers', '{
    "description": "👉 Subscribe now to be the first to know about our upcoming exclusive offers\\n\\n👉 Join our mailing list and get the latest news and special deals before anyone else.",
    "email_placeholder": "👉 Enter your email here",
    "subscribe_button_text": "👉 Subscribe Now",
    "dismiss_button_text": "👉 Maybe later",
    "privacy_note": "👉 🔒 We will never send you spam. You can unsubscribe anytime"
}', true, '{
    "delay": 5000,
    "trigger": "exit_intent",
    "frequency": "once_per_session"
}')
ON CONFLICT DO NOTHING;

-- =====================================================
-- 14. VERIFICATION QUERIES
-- =====================================================

-- Check that all tables have data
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

-- =====================================================
-- 15. SUCCESS MESSAGE
-- =====================================================

SELECT 
    '🎉 LANDING PAGE DATABASE SETUP COMPLETE! 🎉' as result,
    'All tables, data, and RLS policies have been configured successfully from JSON.' as message;

-- =====================================================
-- SETUP SUMMARY
-- =====================================================
-- 
-- ✅ TABLES CREATED (9 total):
-- • hero_section - Headlines, CTAs, pricing, features
-- • why_choose_section - 6 customizable features  
-- • trust_section - Trust elements, guarantees, certifications
-- • product_gallery - Product images and descriptions
-- • offer_pricing - Pricing plans and special offers
-- • customer_reviews - 6 customer testimonials
-- • seo_settings - Complete SEO and meta tags
-- • footer - Links, social media, contact info
-- • popups - All popup content (product details, exit intent)
-- 
-- ✅ RLS POLICIES CONFIGURED:
-- • Public read access for all content (anon/public users)
-- • Write access for authenticated users only
-- 
-- ✅ SAMPLE DATA INSERTED:
-- • All tables populated with data from landing_page.json
-- • All images replaced with placeholder: https://mycdn.com/default.jpg
-- • Frontend-ready data structure with JSONB fields
-- 
-- Ready to use with your Supabase project! 🚀
-- =====================================================
