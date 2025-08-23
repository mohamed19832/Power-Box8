// Database Setup Test Script
// Run this to verify Supabase connection and check table status

import { createClient } from '@supabase/supabase-js';
import dotenv from 'dotenv';

// Load environment variables
dotenv.config();

const supabaseUrl = process.env.VITE_SUPABASE_URL;
const supabaseServiceKey = process.env.VITE_SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !supabaseServiceKey) {
    console.error('❌ Missing Supabase environment variables');
    console.log('Required variables:');
    console.log('- VITE_SUPABASE_URL');
    console.log('- VITE_SUPABASE_SERVICE_ROLE_KEY');
    process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseServiceKey);

async function testDatabaseSetup() {
    console.log('🔍 Testing Supabase Database Setup...\n');
    
    // Test connection
    console.log('1. Testing Connection...');
    try {
        const { data, error } = await supabase.from('_not_exists_').select('*').limit(1);
        if (error && error.code !== 'PGRST116') {
            console.log('❌ Connection failed:', error.message);
            return;
        }
        console.log('✅ Connected to Supabase successfully\n');
    } catch (err) {
        console.log('❌ Connection error:', err.message);
        return;
    }

    // Check required tables
    const requiredTables = [
        'hero_section',
        'why_choose_section', 
        'trust_section',
        'product_gallery',
        'offer_pricing',
        'customer_reviews',
        'seo_settings',
        'footer',
        'popups'
    ];

    console.log('2. Checking Required Tables...');
    const missingTables = [];
    
    for (const table of requiredTables) {
        try {
            const { data, error } = await supabase
                .from(table)
                .select('id')
                .limit(1);
                
            if (error) {
                if (error.code === 'PGRST116' || error.code === '42P01') {
                    console.log(`❌ ${table} - TABLE NOT FOUND`);
                    missingTables.push(table);
                } else {
                    console.log(`⚠️  ${table} - ${error.message}`);
                }
            } else {
                console.log(`✅ ${table} - EXISTS`);
            }
        } catch (err) {
            console.log(`❌ ${table} - ERROR: ${err.message}`);
            missingTables.push(table);
        }
    }

    // Check storage bucket
    console.log('\n3. Checking Storage Bucket...');
    try {
        const { data, error } = await supabase.storage.getBucket('media_assets');
        if (error) {
            console.log('❌ media_assets bucket - NOT FOUND');
        } else {
            console.log('✅ media_assets bucket - EXISTS');
        }
    } catch (err) {
        console.log('❌ Storage check failed:', err.message);
    }

    // Summary and next steps
    console.log('\n' + '='.repeat(50));
    console.log('📋 SUMMARY:');
    
    if (missingTables.length === 0) {
        console.log('🎉 All tables exist! Database setup is complete.');
    } else {
        console.log(`❌ ${missingTables.length} tables are missing:`);
        missingTables.forEach(table => console.log(`   • ${table}`));
        console.log('\n📝 NEXT STEPS:');
        console.log('1. Go to your Supabase Dashboard');
        console.log('2. Navigate to SQL Editor');
        console.log('3. Copy and paste the entire backend.sql file');
        console.log('4. Click "Run" to execute the setup');
        console.log('5. Wait for completion (may take 30-60 seconds)');
        console.log('6. Run this test again to verify');
    }
    console.log('='.repeat(50));
}

// Run the test
testDatabaseSetup().catch(console.error);
