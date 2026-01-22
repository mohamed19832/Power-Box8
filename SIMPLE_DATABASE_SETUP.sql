-- =====================================================
-- SIMPLIFIED DATABASE SETUP - MANUAL APPLICATION
-- =====================================================

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create tables with basic structure first
CREATE TABLE IF NOT EXISTS hero_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    headline TEXT DEFAULT '',
    description TEXT DEFAULT '',
    background_image TEXT DEFAULT '',
    primary_cta_text TEXT DEFAULT 'Get Started',
    primary_cta_link TEXT DEFAULT '#',
    secondary_cta_text TEXT DEFAULT 'Learn More',
    price DECIMAL(10,2) DEFAULT 0.00,
    rating DECIMAL(3,2) DEFAULT 0.00,
    reviews_count INTEGER DEFAULT 0,
    features JSONB DEFAULT '[]'::jsonb,
    delivery_text TEXT DEFAULT '',
    urgency_text TEXT DEFAULT '',
    primary_cta TEXT DEFAULT '',
    secondary_cta TEXT DEFAULT '',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS why_choose_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT DEFAULT 'Why Choose Us?',
    features JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS trust_section (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT DEFAULT 'Why Trust Us',
    trust_elements JSONB DEFAULT '[]'::jsonb,
    guarantees JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS product_gallery (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT DEFAULT 'Product Gallery',
    images JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS offer_pricing (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT DEFAULT 'Special Offer',
    subtitle TEXT DEFAULT '',
    current_price DECIMAL(10,2) DEFAULT 0.00,
    features JSONB DEFAULT '[]'::jsonb,
    cta_text TEXT DEFAULT 'Order Now',
    trust_badges JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS customer_reviews (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    section_title TEXT DEFAULT 'What Our Customers Say',
    overall_rating DECIMAL(3,2) DEFAULT 0.00,
    total_reviews INTEGER DEFAULT 0,
    reviews JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS seo_settings (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    meta_title TEXT DEFAULT '',
    meta_description TEXT DEFAULT '',
    meta_keywords TEXT DEFAULT '',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS footer (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    copyright_text TEXT DEFAULT '',
    social_links JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS popups (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    popup_type VARCHAR(50) DEFAULT 'exit_intent',
    title TEXT DEFAULT '',
    content JSONB DEFAULT '{}'::jsonb,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE hero_section ENABLE ROW LEVEL SECURITY;
ALTER TABLE why_choose_section ENABLE ROW LEVEL SECURITY;
ALTER TABLE trust_section ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_gallery ENABLE ROW LEVEL SECURITY;
ALTER TABLE offer_pricing ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE seo_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE footer ENABLE ROW LEVEL SECURITY;
ALTER TABLE popups ENABLE ROW LEVEL SECURITY;

-- Create basic policies (public read access)
CREATE POLICY "Public read access" ON hero_section FOR SELECT USING (true);
CREATE POLICY "Public read access" ON why_choose_section FOR SELECT USING (true);
CREATE POLICY "Public read access" ON trust_section FOR SELECT USING (true);
CREATE POLICY "Public read access" ON product_gallery FOR SELECT USING (true);
CREATE POLICY "Public read access" ON offer_pricing FOR SELECT USING (true);
CREATE POLICY "Public read access" ON customer_reviews FOR SELECT USING (true);
CREATE POLICY "Public read access" ON seo_settings FOR SELECT USING (true);
CREATE POLICY "Public read access" ON footer FOR SELECT USING (true);
CREATE POLICY "Public read access" ON popups FOR SELECT USING (true);

-- Insert minimal test data
INSERT INTO hero_section (headline, price, rating, reviews_count, features) VALUES (
    'Nutritious Snack Box - 42 Count',
    31.95,
    4.6,
    23,
    '["Fresh snacks", "Fast delivery"]'::jsonb
) ON CONFLICT DO NOTHING;

INSERT INTO why_choose_section (features) VALUES (
    '[{"title": "Quality Snacks", "description": "Premium selection", "icon": "Package"}]'::jsonb
) ON CONFLICT DO NOTHING;

INSERT INTO trust_section (trust_elements, guarantees) VALUES (
    '[{"title": "Pro Seller", "description": "4.75 star rating", "rating": 4.75}]'::jsonb,
    '[{"title": "Free Returns", "description": "Easy returns policy"}]'::jsonb
) ON CONFLICT DO NOTHING;

INSERT INTO product_gallery (images) VALUES (
    '[{"url": "https://example.com/image.jpg", "title": "Product", "alt": "Snack box"}]'::jsonb
) ON CONFLICT DO NOTHING;

INSERT INTO offer_pricing (current_price, features) VALUES (
    31.95,
    '["42 snacks included", "Fast shipping"]'::jsonb
) ON CONFLICT DO NOTHING;

INSERT INTO customer_reviews (overall_rating, total_reviews, reviews) VALUES (
    4.6,
    27,
    '[{"name": "John", "rating": 5, "comment": "Great product!"}]'::jsonb
) ON CONFLICT DO NOTHING;

INSERT INTO seo_settings (meta_title, meta_description) VALUES (
    'Nutritious Snack Box',
    'Quality snacks delivered fast'
) ON CONFLICT DO NOTHING;

INSERT INTO footer (social_links) VALUES (
    '[{"name": "Facebook", "url": "https://facebook.com", "icon": "Facebook"}]'::jsonb
) ON CONFLICT DO NOTHING;

INSERT INTO popups (popup_type, title, content) VALUES (
    'exit_intent',
    'Stay Updated',
    '{"description": "Subscribe for updates"}'::jsonb
) ON CONFLICT DO NOTHING;

-- Verification query
SELECT 'SETUP COMPLETE - Tables created successfully!' as status;
