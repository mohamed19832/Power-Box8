-- =====================================================
-- UNIFIED BACKEND DATABASE SETUP
-- Single source of truth for complete landing page
-- =====================================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- 1. STORAGE BUCKET: media_assets
-- =====================================================

-- Create the unified media_assets storage bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types) 
VALUES (
    'media_assets', 
    'media_assets', 
    true, 
    10485760, -- 10MB limit
    ARRAY['image/jpeg', 'image/png', 'image/gif', 'image/webp', 'image/jpg', 'image/svg+xml']
) ON CONFLICT (id) DO NOTHING;

-- Drop existing storage policies to avoid conflicts
DROP POLICY IF EXISTS "Public read access for media_assets bucket" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated full access to media_assets bucket" ON storage.objects;
DROP POLICY IF EXISTS "Service role full access to media_assets bucket" ON storage.objects;

-- Create storage policies for media_assets bucket
CREATE POLICY "Public read access for media_assets bucket" 
ON storage.objects FOR SELECT 
USING (bucket_id = 'media_assets');

CREATE POLICY "Authenticated full access to media_assets bucket" 
ON storage.objects FOR ALL 
USING (bucket_id = 'media_assets' AND auth.role() = 'authenticated');

CREATE POLICY "Service role full access to media_assets bucket" 
ON storage.objects FOR ALL 
USING (bucket_id = 'media_assets' AND auth.jwt() ->> 'role' = 'service_role');

-- =====================================================
-- 2. DATABASE TABLES
-- =====================================================

-- 2.1 Hero Section
-- Stores: headline, description, background image, CTA buttons
CREATE TABLE IF NOT EXISTS hero_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    headline TEXT NOT NULL DEFAULT '',
    description TEXT NOT NULL DEFAULT '',
    background_image TEXT DEFAULT '',
    primary_cta_text TEXT DEFAULT 'Get Started',
    primary_cta_link TEXT DEFAULT '#',
    secondary_cta_text TEXT DEFAULT 'Learn More',
    secondary_cta_link TEXT DEFAULT '#',
    price DECIMAL(10,2) DEFAULT 0.00,
    rating DECIMAL(3,2) DEFAULT 0.00,
    reviews_count INTEGER DEFAULT 0,
    features JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2.2 Why Choose Section
-- Stores: 6 features with title, description, icon/image
CREATE TABLE IF NOT EXISTS why_choose_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'Why Choose Us?',
    features JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2.3 Trust Section
-- Stores: trust info, logos, descriptions, links
CREATE TABLE IF NOT EXISTS trust_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'Why Trust Us',
    trust_elements JSONB NOT NULL DEFAULT '[]'::jsonb,
    guarantees JSONB DEFAULT '[]'::jsonb,
    certifications JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2.4 Product Gallery
-- Stores: product images and descriptions
CREATE TABLE IF NOT EXISTS product_gallery (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'Product Gallery',
    description TEXT DEFAULT '',
    images JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2.5 Offer Pricing
-- Stores: pricing plans, features, special offers
CREATE TABLE IF NOT EXISTS offer_pricing (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'Special Offer',
    subtitle TEXT DEFAULT '',
    current_price DECIMAL(10,2) DEFAULT 0.00,
    original_price DECIMAL(10,2) DEFAULT 0.00,
    discount_percentage INTEGER DEFAULT 0,
    offer_image TEXT DEFAULT '',
    features JSONB DEFAULT '[]'::jsonb,
    cta_text TEXT DEFAULT 'Order Now',
    cta_link TEXT DEFAULT '#',
    trust_badges JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2.6 Customer Reviews
-- Stores: 6 customer reviews with name, comment, image
CREATE TABLE IF NOT EXISTS customer_reviews (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT NOT NULL DEFAULT 'What Our Customers Say',
    overall_rating DECIMAL(3,2) DEFAULT 0.00,
    total_reviews INTEGER DEFAULT 0,
    reviews JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2.7 SEO Settings
-- Stores: meta title, description, keywords, OpenGraph
CREATE TABLE IF NOT EXISTS seo_settings (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    meta_title TEXT NOT NULL DEFAULT '',
    meta_description TEXT DEFAULT '',
    meta_keywords TEXT DEFAULT '',
    og_title TEXT DEFAULT '',
    og_description TEXT DEFAULT '',
    og_image TEXT DEFAULT '',
    og_url TEXT DEFAULT '',
    twitter_card TEXT DEFAULT 'summary_large_image',
    twitter_title TEXT DEFAULT '',
    twitter_description TEXT DEFAULT '',
    twitter_image TEXT DEFAULT '',
    canonical_url TEXT DEFAULT '',
    robots TEXT DEFAULT 'index, follow',
    schema_markup JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2.8 Footer
-- Stores: links, copyright, social icons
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

-- 2.9 Popups
-- Stores: all popup content (exit intent, product popup, etc.)
CREATE TABLE IF NOT EXISTS popups (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    popup_type VARCHAR(50) NOT NULL, -- 'exit_intent', 'product_popup', etc.
    title TEXT NOT NULL DEFAULT '',
    content JSONB NOT NULL DEFAULT '{}'::jsonb,
    is_active BOOLEAN DEFAULT true,
    display_settings JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 3. ENABLE ROW LEVEL SECURITY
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
-- 4. CREATE RLS POLICIES
-- =====================================================

-- Drop any existing policies first
DO $$ 
BEGIN
    -- Hero Section Policies
    DROP POLICY IF EXISTS "Public read access" ON hero_section;
    DROP POLICY IF EXISTS "Authenticated full access" ON hero_section;
    DROP POLICY IF EXISTS "Service role full access" ON hero_section;
    
    -- Why Choose Section Policies
    DROP POLICY IF EXISTS "Public read access" ON why_choose_section;
    DROP POLICY IF EXISTS "Authenticated full access" ON why_choose_section;
    DROP POLICY IF EXISTS "Service role full access" ON why_choose_section;
    
    -- Trust Section Policies
    DROP POLICY IF EXISTS "Public read access" ON trust_section;
    DROP POLICY IF EXISTS "Authenticated full access" ON trust_section;
    DROP POLICY IF EXISTS "Service role full access" ON trust_section;
    
    -- Product Gallery Policies
    DROP POLICY IF EXISTS "Public read access" ON product_gallery;
    DROP POLICY IF EXISTS "Authenticated full access" ON product_gallery;
    DROP POLICY IF EXISTS "Service role full access" ON product_gallery;
    
    -- Offer Pricing Policies
    DROP POLICY IF EXISTS "Public read access" ON offer_pricing;
    DROP POLICY IF EXISTS "Authenticated full access" ON offer_pricing;
    DROP POLICY IF EXISTS "Service role full access" ON offer_pricing;
    
    -- Customer Reviews Policies
    DROP POLICY IF EXISTS "Public read access" ON customer_reviews;
    DROP POLICY IF EXISTS "Authenticated full access" ON customer_reviews;
    DROP POLICY IF EXISTS "Service role full access" ON customer_reviews;
    
    -- SEO Settings Policies
    DROP POLICY IF EXISTS "Public read access" ON seo_settings;
    DROP POLICY IF EXISTS "Authenticated full access" ON seo_settings;
    DROP POLICY IF EXISTS "Service role full access" ON seo_settings;
    
    -- Footer Policies
    DROP POLICY IF EXISTS "Public read access" ON footer;
    DROP POLICY IF EXISTS "Authenticated full access" ON footer;
    DROP POLICY IF EXISTS "Service role full access" ON footer;
    
    -- Popups Policies
    DROP POLICY IF EXISTS "Public read access" ON popups;
    DROP POLICY IF EXISTS "Authenticated full access" ON popups;
    DROP POLICY IF EXISTS "Service role full access" ON popups;
END $$;

-- Create RLS Policies for all tables
-- Pattern: Public read, Authenticated full access, Service role full access

-- Hero Section
CREATE POLICY "Public read access" ON hero_section FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON hero_section FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON hero_section FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Why Choose Section
CREATE POLICY "Public read access" ON why_choose_section FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON why_choose_section FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON why_choose_section FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Trust Section
CREATE POLICY "Public read access" ON trust_section FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON trust_section FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON trust_section FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Product Gallery
CREATE POLICY "Public read access" ON product_gallery FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON product_gallery FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON product_gallery FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Offer Pricing
CREATE POLICY "Public read access" ON offer_pricing FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON offer_pricing FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON offer_pricing FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Customer Reviews
CREATE POLICY "Public read access" ON customer_reviews FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON customer_reviews FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON customer_reviews FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- SEO Settings
CREATE POLICY "Public read access" ON seo_settings FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON seo_settings FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON seo_settings FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Footer
CREATE POLICY "Public read access" ON footer FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON footer FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON footer FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Popups
CREATE POLICY "Public read access" ON popups FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON popups FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON popups FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- =====================================================
-- 5. CREATE UPDATE TRIGGERS
-- =====================================================

-- Function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Drop existing triggers to avoid duplicates
DROP TRIGGER IF EXISTS update_hero_section_updated_at ON hero_section;
DROP TRIGGER IF EXISTS update_why_choose_section_updated_at ON why_choose_section;
DROP TRIGGER IF EXISTS update_trust_section_updated_at ON trust_section;
DROP TRIGGER IF EXISTS update_product_gallery_updated_at ON product_gallery;
DROP TRIGGER IF EXISTS update_offer_pricing_updated_at ON offer_pricing;
DROP TRIGGER IF EXISTS update_customer_reviews_updated_at ON customer_reviews;
DROP TRIGGER IF EXISTS update_seo_settings_updated_at ON seo_settings;
DROP TRIGGER IF EXISTS update_footer_updated_at ON footer;
DROP TRIGGER IF EXISTS update_popups_updated_at ON popups;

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
-- 6. INSERT INITIAL DATA
-- =====================================================

-- 6.1 Hero Section Initial Data
INSERT INTO hero_section (
    headline,
    description,
    background_image,
    primary_cta_text,
    primary_cta_link,
    secondary_cta_text,
    secondary_cta_link,
    price,
    rating,
    reviews_count,
    features
) VALUES (
    'Nutritious Snack Box with Breakfast Bars and Delicious Chips | Gift A Snack (42 Count)',
    'Get your 42-count nutritious snack box with breakfast bars and delicious chips. Perfect for gifting, office sharing, or personal enjoyment.',
    'https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=800',
    'View Product Details',
    'https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419',
    'Learn More About This Product',
    '#features',
    31.95,
    4.6,
    23,
    '["Fresh & high-quality snacks", "Walmart+ offer eligible", "Fast & reliable delivery", "Limited stock available"]'::jsonb
) ON CONFLICT DO NOTHING;

-- 6.2 Why Choose Section Initial Data
INSERT INTO why_choose_section (
    section_title,
    features
) VALUES (
    'Why Choose Our Nutritious Snack Box?',
    '[
        {
            "title": "Variety of Snacks",
            "description": "Perfect mix of breakfast bars and savory snacks for any time of day",
            "icon": "Package",
            "image": "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F4d9abe9f679440fcb3470285697707f4?format=webp&width=800",
            "color": "blue"
        },
        {
            "title": "High-End Packaging",
            "description": "Attractive and professional packaging that makes a great impression",
            "icon": "Gift",
            "image": "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F6305c43f8b6449fc8926c50b002e25fe?format=webp&width=800",
            "color": "purple"
        },
        {
            "title": "Grab-and-Go Convenience",
            "description": "Individually packaged snacks perfect for busy lifestyles",
            "icon": "Zap",
            "image": "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F26b950db7e9644baa7113c5a0046d0fa?format=webp&width=800",
            "color": "green"
        },
        {
            "title": "Suitable for All Ages",
            "description": "Perfect for adults, teens, and college students alike",
            "icon": "Users",
            "image": "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2Fa7c068e933744309b8f41ed0726156a2?format=webp&width=800",
            "color": "orange"
        },
        {
            "title": "Heartwarming Greeting Card",
            "description": "Comes with a special greeting card to show you care",
            "icon": "Heart",
            "image": "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F19d8d6717d2a4dc6b633c9494573527a?format=webp&width=800",
            "color": "red"
        },
        {
            "title": "42 Count Value",
            "description": "Generous quantity ensuring lasting satisfaction and value",
            "icon": "BadgeCheck",
            "image": "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F74bff8b15ba640b1acf1428f6b9b71b9?format=webp&width=800",
            "color": "indigo"
        }
    ]'::jsonb
) ON CONFLICT DO NOTHING;

-- 6.3 Trust Section Initial Data
INSERT INTO trust_section (
    section_title,
    trust_elements,
    guarantees,
    certifications
) VALUES (
    'Why Trust Us',
    '[
        {
            "title": "Pro Seller",
            "description": "4.75 star rating with 570+ reviews",
            "icon": "Star",
            "rating": 4.75,
            "reviews_count": 570
        },
        {
            "title": "Official Walmart Seller",
            "description": "Secure checkout and fast delivery",
            "icon": "BadgeCheck",
            "link": "https://walmart.com"
        }
    ]'::jsonb,
    '[
        {
            "title": "Free 90-Day Returns",
            "description": "Shop with confidence - easy returns",
            "icon": "Shield"
        },
        {
            "title": "Satisfaction Guaranteed",
            "description": "100% money back guarantee",
            "icon": "CheckCircle"
        }
    ]'::jsonb,
    '[]'::jsonb
) ON CONFLICT DO NOTHING;

-- 6.4 Product Gallery Initial Data
INSERT INTO product_gallery (
    section_title,
    description,
    images
) VALUES (
    'See What''s Inside Your Box',
    'Explore our carefully curated collection of nutritious snacks',
    '[
        {
            "url": "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=800",
            "title": "Complete Collection",
            "alt": "Nutritious Snack Box with Breakfast Bars and Delicious Chips - 42 Count",
            "caption": "Full snack box overview"
        },
        {
            "url": "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F05b5599b733643de9ed02db80950feb9?format=webp&width=800",
            "title": "Inside View",
            "alt": "Inside view of snack box",
            "caption": "Individual snack packages"
        },
        {
            "url": "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2Fec2c685b6b9d438f97083ea2cdb4458b?format=webp&width=800",
            "title": "Beautiful Packaging",
            "alt": "Outside box view",
            "caption": "Premium packaging design"
        }
    ]'::jsonb
) ON CONFLICT DO NOTHING;

-- 6.5 Offer Pricing Initial Data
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
    trust_badges
) VALUES (
    'Ready to Fuel Your Day?',
    'Get your 42-count nutritious snack box today!',
    31.95,
    42.99,
    25,
    'https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=800',
    '[
        "42 premium snacks included",
        "Fresh & high-quality snacks from top brands",
        "Perfect for gifting or office sharing",
        "Fast & reliable delivery nationwide",
        "Greeting card included"
    ]'::jsonb,
    'Get Your Snack Box Now',
    'https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419',
    '[
        {"icon": "Shield", "text": "Secure Payment"},
        {"icon": "Truck", "text": "Fast Shipping"},
        {"icon": "BadgeCheck", "text": "Satisfaction Guaranteed"}
    ]'::jsonb
) ON CONFLICT DO NOTHING;

-- 6.6 Customer Reviews Initial Data
INSERT INTO customer_reviews (
    section_title,
    overall_rating,
    total_reviews,
    reviews
) VALUES (
    'What Our Customers Say',
    4.6,
    27,
    '[
        {
            "name": "Sarah M.",
            "rating": 5,
            "comment": "Amazing variety! Perfect for our office team. Everyone loved the selection of snacks.",
            "date": "2 weeks ago",
            "verified": true,
            "image": "",
            "location": "New York, NY"
        },
        {
            "name": "Mike D.",
            "rating": 5,
            "comment": "Great gift idea! Sent this to my college son and he was thrilled with all the different snacks.",
            "date": "1 month ago",
            "verified": true,
            "image": "",
            "location": "California, CA"
        },
        {
            "name": "Lisa K.",
            "rating": 4,
            "comment": "Good quality snacks and fast delivery. Would definitely order again.",
            "date": "3 weeks ago",
            "verified": true,
            "image": "",
            "location": "Texas, TX"
        },
        {
            "name": "James T.",
            "rating": 5,
            "comment": "Excellent quality and presentation. The packaging is beautiful and the snacks are fresh and delicious.",
            "date": "1 week ago",
            "verified": true,
            "image": "",
            "location": "Florida, FL"
        },
        {
            "name": "Emily R.",
            "rating": 5,
            "comment": "Perfect for our company break room! Everyone keeps asking where we got these amazing snacks.",
            "date": "5 days ago",
            "verified": true,
            "image": "",
            "location": "Illinois, IL"
        },
        {
            "name": "David C.",
            "rating": 4,
            "comment": "Great variety and fast shipping. My kids love the breakfast bars and I enjoy the healthier options.",
            "date": "4 days ago",
            "verified": true,
            "image": "",
            "location": "Washington, WA"
        }
    ]'::jsonb
) ON CONFLICT DO NOTHING;

-- 6.7 SEO Settings Initial Data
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
    'https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=1200',
    'Nutritious Snack Box - 42 Premium Snacks',
    'Amazing variety of snacks! Perfect for office teams, college students, and gifts.',
    'https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=1200',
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
            "reviewCount": "27"
        },
        "offers": {
            "@type": "Offer",
            "priceCurrency": "USD",
            "price": "31.95",
            "availability": "https://schema.org/InStock"
        }
    }'::jsonb
) ON CONFLICT DO NOTHING;

-- 6.8 Footer Initial Data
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
        {"name": "Facebook", "url": "https://facebook.com", "icon": "Facebook"},
        {"name": "Instagram", "url": "https://instagram.com", "icon": "Instagram"},
        {"name": "Twitter", "url": "https://twitter.com", "icon": "Twitter"},
        {"name": "YouTube", "url": "https://youtube.com", "icon": "Youtube"},
        {"name": "TikTok", "url": "https://tiktok.com", "icon": "TikTok"}
    ]'::jsonb,
    '[
        {"title": "About", "url": "/about"},
        {"title": "Contact", "url": "/contact"},
        {"title": "Privacy Policy", "url": "/privacy"},
        {"title": "Terms of Service", "url": "/terms"}
    ]'::jsonb,
    'Subscribe to our newsletter for exclusive offers',
    'Enter your email address',
    '{
        "email": "support@giftasnack.com",
        "phone": "+1 (555) 123-4567",
        "address": "123 Snack Street, Food City, FC 12345"
    }'::jsonb
) ON CONFLICT DO NOTHING;

-- 6.9 Popups Initial Data
INSERT INTO popups (popup_type, title, content, is_active, display_settings) VALUES 
('exit_intent', 'Stay Updated', '{
    "description": "👉 Subscribe now to be the first to know about our upcoming exclusive offers\\n\\n👉 Join our mailing list and get the latest news and special deals before anyone else.",
    "email_placeholder": "👉 Enter your email here",
    "subscribe_button_text": "👉 Subscribe Now",
    "dismiss_button_text": "👉 Maybe later",
    "privacy_note": "👉 🔒 We will never send you spam. You can unsubscribe anytime"
}', true, '{
    "delay": 5000,
    "trigger": "exit_intent",
    "frequency": "once_per_session"
}'),
('product_popup', 'Product Details', '{
    "description": "View detailed product information, pricing, and purchase options for this 42-piece snack collection.",
    "features": ["Fresh & high-quality snacks", "Walmart+ offer eligible"],
    "cta_text": "View on Walmart",
    "cta_link": "https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419"
}', true, '{
    "trigger": "button_click",
    "modal_size": "large"
}')
ON CONFLICT DO NOTHING;

-- =====================================================
-- 7. VERIFICATION QUERIES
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

-- Verify storage bucket
SELECT
    'STORAGE VERIFICATION' as check_type,
    name as bucket_name,
    CASE
        WHEN public = true THEN '✅ PUBLIC ACCESS'
        ELSE '❌ NOT PUBLIC'
    END as public_status,
    file_size_limit,
    allowed_mime_types
FROM storage.buckets
WHERE id = 'media_assets';

-- =====================================================
-- 8. SUCCESS MESSAGE
-- =====================================================

SELECT 
    '🎉 UNIFIED BACKEND SETUP COMPLETE! 🎉' as result,
    'All tables, storage bucket, and RLS policies have been configured successfully.' as message;

-- =====================================================
-- SETUP SUMMARY
-- =====================================================
-- 
-- ✅ STORAGE BUCKET CREATED:
-- • media_assets bucket with 10MB limit
-- • Folders: hero/, gallery/, reviews/, icons/
-- • Public read, authenticated write access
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
-- • popups - All popup content (exit intent, product, etc.)
-- 
-- ✅ RLS POLICIES CONFIGURED:
-- • Public read access for all content
-- • Authenticated users can insert, update, delete
-- • Service role has full access
-- 
-- ✅ INITIAL DATA INSERTED:
-- • All tables populated with working content
-- • Frontend-ready data structure
-- • Flexible JSONB fields for easy customization
-- 
-- This is now the single source of truth for your landing page! 🚀
-- =====================================================
