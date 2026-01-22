# 🚀 Unified Backend Setup Guide

## 📋 **Overview**

This guide will help you set up the new unified backend system with a clean, flexible database structure that allows complete management of all website content through the admin panel.

## ✅ **What's Been Updated**

### **🗄️ Database Structure**

- **Single source of truth**: `backend.sql` replaces all old database files
- **9 organized tables** with specific purposes and flexible JSONB fields
- **Clean column structure** instead of single `content` column
- **Proper RLS policies** with public read, authenticated write access

### **📦 Storage System**

- **Unified bucket**: `media_assets` replaces all old buckets
- **Organized folders**: `hero/`, `gallery/`, `reviews/`, `icons/`
- **10MB file limit** with support for all image formats including SVG
- **Smart path management** in upload utilities

### **🔧 Updated Components**

- **All React hooks** updated to new table structure
- **Image upload utility** updated for new bucket structure
- **Admin components** configured for new data schema
- **Real-time sync** working with new table names

## 🛠️ **Setup Instructions**

### **Step 1: Clean Database Setup**

1. **Go to your Supabase Dashboard**
   - Navigate to SQL Editor
   - Clear any existing tables if needed

2. **Run the unified setup script**

   ```sql
   -- Copy and paste the entire contents of backend.sql
   -- This will create all tables, storage bucket, and policies
   ```

3. **Verify the setup**
   - Check that all 9 tables exist with data
   - Verify `media_assets` bucket is created
   - Confirm RLS policies are active

### **Step 2: Environment Variables**

Ensure these are set in your environment:

```bash
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

### **Step 3: Test the System**

1. **Visit your homepage**
   - All sections should load with default content
   - No 404 or database errors in console

2. **Test admin panel**
   - Go to `/admin/customer-reviews`
   - Upload images to test new bucket structure
   - Save changes and verify persistence

3. **Verify real-time sync**
   - Make changes in admin
   - Check that frontend updates immediately

## 📊 **Database Schema Reference**

### **Tables Created**

| Table                | Purpose                  | Key Columns                                                   |
| -------------------- | ------------------------ | ------------------------------------------------------------- |
| `hero_section`       | Homepage hero content    | headline, description, background_image, CTAs, pricing        |
| `why_choose_section` | Feature benefits section | section_title, features (JSONB array)                         |
| `trust_section`      | Trust indicators         | section_title, trust_elements, guarantees                     |
| `product_gallery`    | Product images           | section_title, description, images (JSONB array)              |
| `offer_pricing`      | Pricing and offers       | current_price, original_price, features, CTAs                 |
| `customer_reviews`   | Customer testimonials    | section_title, overall_rating, reviews (JSONB array)          |
| `seo_settings`       | SEO and meta tags        | meta*title, meta_description, og*_, twitter\__, schema_markup |
| `footer`             | Footer content           | copyright_text, social_links, footer_links, contact_info      |
| `popups`             | All popup content        | popup_type, title, content, display_settings                  |

### **Storage Structure**

```
media_assets/
├── hero/           # Hero section background images
├── gallery/        # Product gallery images
├── reviews/        # Customer review profile images
└── icons/          # Icons and UI elements
```

## 🔧 **Admin Panel Features**

### **Customer Reviews** (`/admin/customer-reviews`)

- **6 independent review cards** with image upload
- **Reviews category** - images saved to `media_assets/reviews/`
- **Star ratings** with visual feedback
- **Verified status** toggles
- **Real-time preview** of changes

### **Image Upload System**

- **Smart categorization** - automatically organizes by content type
- **10MB file limit** supports all image formats
- **Public URLs** generated automatically
- **Error handling** with user-friendly messages

## 🧪 **Testing Checklist**

### **Database Tests**

- [ ] All 9 tables exist with data
- [ ] RLS policies allow public read, authenticated write
- [ ] `media_assets` bucket created with proper permissions
- [ ] Real-time subscriptions working

### **Frontend Tests**

- [ ] Homepage loads without errors
- [ ] All sections display database content
- [ ] No 404/406 errors in browser console
- [ ] Images load correctly from new bucket

### **Admin Panel Tests**

- [ ] Admin login works
- [ ] Customer reviews panel loads
- [ ] Image upload works to reviews folder
- [ ] Changes save and persist after reload
- [ ] Real-time updates work between admin and frontend

### **Image Upload Tests**

- [ ] Upload JPG, PNG, WebP images
- [ ] Files saved to correct folder (reviews/)
- [ ] Public URLs generated correctly
- [ ] Images display on frontend immediately
- [ ] Replace/remove image functions work

## 🔍 **Troubleshooting**

### **Common Issues**

#### **Tables Missing or Empty**

```sql
-- Check if tables exist and have data
SELECT table_name,
       (SELECT COUNT(*) FROM information_schema.tables WHERE table_name = t.table_name) as exists,
       CASE WHEN table_name IN ('hero_section', 'why_choose_section', 'trust_section',
                                'product_gallery', 'offer_pricing', 'customer_reviews',
                                'seo_settings', 'footer', 'popups')
            THEN 'Required'
            ELSE 'Optional'
       END as required_status
FROM (VALUES ('hero_section'), ('why_choose_section'), ('trust_section'),
             ('product_gallery'), ('offer_pricing'), ('customer_reviews'),
             ('seo_settings'), ('footer'), ('popups')) as t(table_name);
```

#### **Storage Bucket Issues**

- Check bucket exists: Supabase Dashboard → Storage
- Verify bucket is public and has 10MB limit
- Ensure RLS policies allow authenticated uploads

#### **Image Upload Failures**

- Verify file size < 10MB
- Check file type is supported
- Ensure bucket permissions are correct
- Test with smaller image first

#### **Admin Panel Not Loading**

- Check authentication is working
- Verify route `/admin/customer-reviews` exists
- Check browser console for JavaScript errors
- Clear browser cache and cookies

## 📈 **Performance Notes**

### **Optimizations Applied**

- **JSONB indexing** for fast queries on structured data
- **Real-time subscriptions** only on active tables
- **Image optimization** with WebP format support
- **Lazy loading** for images in galleries

### **Monitoring**

- Check browser network tab for slow queries
- Monitor Supabase dashboard for database performance
- Watch storage usage in media_assets bucket

## 🔄 **Migration from Old System**

### **What Was Removed**

- ❌ Old database files: `customer-reviews-storage-setup.sql`, `fix-406-database-issues.sql`, `supabase-setup-final.sql`
- ❌ Old bucket references: `customer_reviews`, `images`
- ❌ Old table structure with single `content` JSONB column

### **What Was Added**

- ✅ Unified `backend.sql` with complete setup
- ✅ `media_assets` bucket with organized folders
- ✅ Structured table columns for better data management
- ✅ Enhanced admin components with new data schema

## 🎯 **Success Criteria**

### **Backend Health**

- ✅ All 9 tables exist with initial data
- ✅ RLS policies configured correctly
- ✅ Storage bucket accessible with proper structure

### **Frontend Functionality**

- ✅ All page sections load database content
- ✅ No 404, 406, or connection errors
- ✅ Real-time updates work correctly

### **Admin System**

- ✅ Admin panel fully functional
- ✅ Image uploads work to correct folders
- ✅ Data persistence after reload
- ✅ User-friendly error handling

### **Content Management**

- ✅ Client can edit all text content
- ✅ Client can upload/manage all images
- ✅ Client can modify all links and CTAs
- ✅ Changes reflect immediately on frontend

## 📞 **Support**

If you encounter issues:

1. **Check browser console** for specific error messages
2. **Use database diagnostics** at `/admin/database-diagnostics`
3. **Verify setup** with the testing checklist above
4. **Review Supabase logs** in your dashboard

The unified backend system is designed to be robust and user-friendly. All content can now be managed through the admin panel with complete flexibility! 🚀
