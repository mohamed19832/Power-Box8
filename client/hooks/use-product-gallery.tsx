import {
  createContext,
  useContext,
  useEffect,
  useState,
  ReactNode,
} from "react";
import { supabase } from "@/lib/supabaseClient";
import { logDatabaseError } from "@/lib/error-handler";

interface GalleryImage {
  url: string;
  title: string;
  alt: string;
  caption?: string;
}

interface ProductGalleryData {
  section_title: string;
  description: string;
  images: GalleryImage[];
}

interface ProductGalleryContextType {
  productGalleryData: ProductGalleryData;
  updateProductGalleryData: (data: Partial<ProductGalleryData>) => void;
  isLoading: boolean;
}

const defaultProductGalleryData: ProductGalleryData = {
  section_title: "See What's Inside Your Box",
  description: "Explore our carefully curated collection of nutritious snacks",
  images: [
    {
      url: "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=800",
      title: "Complete Collection",
      alt: "Nutritious Snack Box with Breakfast Bars and Delicious Chips - 42 Count",
      caption: "Full snack box overview",
    },
    {
      url: "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F05b5599b733643de9ed02db80950feb9?format=webp&width=800",
      title: "Inside View",
      alt: "Inside view of snack box",
      caption: "Individual snack packages",
    },
    {
      url: "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2Fec2c685b6b9d438f97083ea2cdb4458b?format=webp&width=800",
      title: "Beautiful Packaging",
      alt: "Outside box view",
      caption: "Premium packaging design",
    },
  ],
};

const ProductGalleryContext = createContext<
  ProductGalleryContextType | undefined
>(undefined);

export function ProductGalleryProvider({ children }: { children: ReactNode }) {
  const [productGalleryData, setProductGalleryData] =
    useState<ProductGalleryData>(defaultProductGalleryData);
  const [isLoading, setIsLoading] = useState(true);

  const loadProductGalleryData = async () => {
    try {
      const { data, error } = await supabase
        .from("product_gallery")
        .select("*")
        .single();

      if (error) {
        if (error.code === "PGRST116" || error.code === "42P01") {
          console.info("Product gallery table not found, using default data");
        } else {
          logDatabaseError("Error loading product gallery data", error);
        }
        setProductGalleryData(defaultProductGalleryData);
        return;
      }

      if (data) {
        // Map database data to our interface
        const mappedData: ProductGalleryData = {
          section_title:
            data.section_title || defaultProductGalleryData.section_title,
          description:
            data.description || defaultProductGalleryData.description,
          images: Array.isArray(data.images)
            ? data.images
            : defaultProductGalleryData.images,
        };
        setProductGalleryData(mappedData);
      } else {
        setProductGalleryData(defaultProductGalleryData);
      }
    } catch (error) {
      logDatabaseError("Catch block - product gallery error", error);
      console.info(
        "Using default product gallery data due to database connection issue",
      );
      setProductGalleryData(defaultProductGalleryData);
    } finally {
      setIsLoading(false);
    }
  };

  const updateProductGalleryData = (newData: Partial<ProductGalleryData>) => {
    setProductGalleryData((prev) => {
      // Safe update that preserves structure
      return {
        section_title: newData.section_title ?? prev.section_title,
        description: newData.description ?? prev.description,
        images: Array.isArray(newData.images) ? newData.images : prev.images,
      };
    });
  };

  useEffect(() => {
    loadProductGalleryData();

    // Set up real-time subscription
    const channel = supabase
      .channel("product_gallery_changes")
      .on(
        "postgres_changes",
        {
          event: "*",
          schema: "public",
          table: "product_gallery",
        },
        (payload) => {
          console.log("Product gallery updated:", payload);
          if (payload.new) {
            const data = payload.new;
            const mappedData: ProductGalleryData = {
              section_title:
                data.section_title || defaultProductGalleryData.section_title,
              description:
                data.description || defaultProductGalleryData.description,
              images: Array.isArray(data.images)
                ? data.images
                : defaultProductGalleryData.images,
            };
            setProductGalleryData(mappedData);
          }
        },
      )
      .subscribe();

    // Cleanup subscription on unmount
    return () => {
      supabase.removeChannel(channel);
    };
  }, []);

  return (
    <ProductGalleryContext.Provider
      value={{ productGalleryData, updateProductGalleryData, isLoading }}
    >
      {children}
    </ProductGalleryContext.Provider>
  );
}

export function useProductGallery() {
  const context = useContext(ProductGalleryContext);
  if (context === undefined) {
    throw new Error(
      "useProductGallery must be used within a ProductGalleryProvider",
    );
  }
  return context;
}
