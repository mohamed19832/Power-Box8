-- Fix missing popup tables that cause 406 errors
-- The frontend expects separate tables for different popup types

-- Create product_popup table
CREATE TABLE IF NOT EXISTS product_popup (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    title TEXT DEFAULT 'Product Details',
    content JSONB DEFAULT '{
        "description": "View detailed product information, pricing, and purchase options for this 42-piece snack collection.",
        "features": ["Fresh & high-quality snacks", "Walmart+ offer eligible"],
        "cta_text": "View on Walmart",
        "cta_link": "https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419"
    }'::jsonb,
    is_active BOOLEAN DEFAULT true,
    display_settings JSONB DEFAULT '{
        "trigger": "button_click",
        "modal_size": "large"
    }'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create exit_intent_popup table  
CREATE TABLE IF NOT EXISTS exit_intent_popup (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    title TEXT DEFAULT 'Stay Updated',
    content JSONB DEFAULT '{
        "description": "👉 Subscribe now to be the first to know about our upcoming exclusive offers\\n\\n��� Join our mailing list and get the latest news and special deals before anyone else.",
        "email_placeholder": "👉 Enter your email here",
        "subscribe_button_text": "👉 Subscribe Now",
        "dismiss_button_text": "👉 Maybe later",
        "privacy_note": "👉 🔒 We will never send you spam. You can unsubscribe anytime"
    }'::jsonb,
    is_active BOOLEAN DEFAULT true,
    display_settings JSONB DEFAULT '{
        "delay": 5000,
        "trigger": "exit_intent",
        "frequency": "once_per_session"
    }'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS for new tables
ALTER TABLE product_popup ENABLE ROW LEVEL SECURITY;
ALTER TABLE exit_intent_popup ENABLE ROW LEVEL SECURITY;

-- Drop existing policies to avoid conflicts
DROP POLICY IF EXISTS "Public read access" ON product_popup;
DROP POLICY IF EXISTS "Authenticated full access" ON product_popup;
DROP POLICY IF EXISTS "Service role full access" ON product_popup;

DROP POLICY IF EXISTS "Public read access" ON exit_intent_popup;
DROP POLICY IF EXISTS "Authenticated full access" ON exit_intent_popup;
DROP POLICY IF EXISTS "Service role full access" ON exit_intent_popup;

-- Create RLS policies for popup tables
CREATE POLICY "Public read access" ON product_popup FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON product_popup FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON product_popup FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

CREATE POLICY "Public read access" ON exit_intent_popup FOR SELECT USING (true);
CREATE POLICY "Authenticated full access" ON exit_intent_popup FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Service role full access" ON exit_intent_popup FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- Insert initial data for product popup
INSERT INTO product_popup (title, content, is_active, display_settings) VALUES (
    'Product Details',
    '{
        "description": "View detailed product information, pricing, and purchase options for this 42-piece snack collection.",
        "features": ["Fresh & high-quality snacks", "Walmart+ offer eligible", "Fast & reliable delivery", "Limited stock available"],
        "cta_text": "View on Walmart",
        "cta_link": "https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419"
    }'::jsonb,
    true,
    '{
        "trigger": "button_click",
        "modal_size": "large"
    }'::jsonb
) ON CONFLICT DO NOTHING;

-- Insert initial data for exit intent popup
INSERT INTO exit_intent_popup (title, content, is_active, display_settings) VALUES (
    'Stay Updated',
    '{
        "description": "👉 Subscribe now to be the first to know about our upcoming exclusive offers\\n\\n👉 Join our mailing list and get the latest news and special deals before anyone else.",
        "email_placeholder": "👉 Enter your email here",
        "subscribe_button_text": "👉 Subscribe Now",
        "dismiss_button_text": "👉 Maybe later",
        "privacy_note": "👉 🔒 We will never send you spam. You can unsubscribe anytime"
    }'::jsonb,
    true,
    '{
        "delay": 5000,
        "trigger": "exit_intent",
        "frequency": "once_per_session"
    }'::jsonb
) ON CONFLICT DO NOTHING;

-- Verification
SELECT 'POPUP TABLES CREATED SUCCESSFULLY!' as status;
SELECT 'product_popup' as table_name, COUNT(*) as record_count FROM product_popup;
SELECT 'exit_intent_popup' as table_name, COUNT(*) as record_count FROM exit_intent_popup;
