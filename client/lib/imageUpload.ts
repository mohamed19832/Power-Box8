import { supabase } from "./supabaseClient";

interface UploadResult {
  success: boolean;
  url?: string;
  error?: string;
}

/**
 * Enhanced image upload utility for media_assets bucket with structured folders
 * @param file - The image file to upload
 * @param category - The category for organizing uploads ('hero', 'gallery', 'reviews', 'icons')
 * @returns Promise with success status, URL, or error message
 */
export async function uploadImageToSupabase(
  file: File,
  category: string = "gallery",
): Promise<UploadResult> {
  try {
    // Validate file type
    const allowedTypes = [
      "image/jpeg",
      "image/jpg",
      "image/png",
      "image/gif",
      "image/webp",
      "image/svg+xml",
    ];
    if (!allowedTypes.includes(file.type)) {
      return {
        success: false,
        error:
          "Invalid file type. Please upload a JPEG, PNG, GIF, WebP, or SVG image.",
      };
    }

    // Validate file size (10MB limit)
    const maxSize = 10 * 1024 * 1024; // 10MB in bytes
    if (file.size > maxSize) {
      return {
        success: false,
        error: "File too large. Please upload an image smaller than 10MB.",
      };
    }

    // Generate unique filename with timestamp and random string
    const timestamp = Date.now();
    const randomString = Math.random().toString(36).substring(2, 15);
    const fileExtension = file.name.split(".").pop()?.toLowerCase() || "jpg";

    // Validate category and set appropriate folder path
    const validCategories = ["hero", "gallery", "reviews", "icons"];
    const folderCategory = validCategories.includes(category.toLowerCase())
      ? category.toLowerCase()
      : "gallery";

    const fileName = `${folderCategory}-${timestamp}-${randomString}.${fileExtension}`;
    const filePath = `${folderCategory}/${fileName}`;

    // Upload file to Supabase Storage with correct path
    const { data, error } = await supabase.storage
      .from("media_assets")
      .upload(filePath, file, {
        cacheControl: "3600",
        upsert: false,
      });

    if (error) {
      console.error("Supabase upload error:", error);
      return {
        success: false,
        error: `Upload failed: ${error.message}`,
      };
    }

    if (!data) {
      return {
        success: false,
        error: "Upload failed: No data returned from Supabase.",
      };
    }

    // Get the public URL for the uploaded file
    const { data: urlData } = supabase.storage
      .from("media_assets")
      .getPublicUrl(data.path);

    if (!urlData?.publicUrl) {
      return {
        success: false,
        error: "Failed to get public URL for uploaded image.",
      };
    }

    console.log(
      `✅ Image uploaded successfully to media_assets/${folderCategory}:`,
      urlData.publicUrl,
    );

    return {
      success: true,
      url: urlData.publicUrl,
    };
  } catch (error) {
    console.error("Image upload exception:", error);
    return {
      success: false,
      error:
        error instanceof Error
          ? error.message
          : "Unknown upload error occurred.",
    };
  }
}

/**
 * Delete an image from Supabase Storage
 * @param imageUrl - The full URL of the image to delete
 * @param category - The category the image is stored in
 * @returns Promise with success status
 */
export async function deleteImageFromSupabase(
  imageUrl: string,
  category: string = "gallery",
): Promise<{ success: boolean; error?: string }> {
  try {
    // Extract filename from URL
    const urlParts = imageUrl.split("/");
    const fileName = urlParts[urlParts.length - 1];

    if (!fileName) {
      return {
        success: false,
        error: "Invalid image URL - cannot extract filename.",
      };
    }

    // Validate category and construct file path
    const validCategories = ["hero", "gallery", "reviews", "icons"];
    const folderCategory = validCategories.includes(category.toLowerCase())
      ? category.toLowerCase()
      : "gallery";

    const filePath = `${folderCategory}/${fileName}`;

    // Delete from Supabase Storage
    const { error } = await supabase.storage
      .from("media_assets")
      .remove([filePath]);

    if (error) {
      console.error("Supabase delete error:", error);
      return {
        success: false,
        error: `Delete failed: ${error.message}`,
      };
    }

    console.log(
      `✅ Image deleted successfully from media_assets/${folderCategory}:`,
      fileName,
    );

    return {
      success: true,
    };
  } catch (error) {
    console.error("Image delete exception:", error);
    return {
      success: false,
      error:
        error instanceof Error
          ? error.message
          : "Unknown delete error occurred.",
    };
  }
}

/**
 * List all images in a specific category folder
 * @param category - The category folder to list ('hero', 'gallery', 'reviews', 'icons')
 * @returns Promise with list of image URLs
 */
export async function listImagesInCategory(
  category: string = "gallery",
): Promise<{ success: boolean; images?: string[]; error?: string }> {
  try {
    const validCategories = ["hero", "gallery", "reviews", "icons"];
    const folderCategory = validCategories.includes(category.toLowerCase())
      ? category.toLowerCase()
      : "gallery";

    const { data, error } = await supabase.storage
      .from("media_assets")
      .list(folderCategory, {
        limit: 100,
        sortBy: { column: "created_at", order: "desc" },
      });

    if (error) {
      return {
        success: false,
        error: `Failed to list images: ${error.message}`,
      };
    }

    if (!data) {
      return {
        success: true,
        images: [],
      };
    }

    // Generate public URLs for all images
    const images = data
      .filter((file) => file.name && !file.name.includes("/")) // Only files, not folders
      .map((file) => {
        const { data: urlData } = supabase.storage
          .from("media_assets")
          .getPublicUrl(`${folderCategory}/${file.name}`);
        return urlData.publicUrl;
      })
      .filter(Boolean);

    return {
      success: true,
      images,
    };
  } catch (error) {
    return {
      success: false,
      error:
        error instanceof Error
          ? error.message
          : "Unknown error occurred while listing images.",
    };
  }
}
