import {
  createContext,
  useContext,
  useEffect,
  useState,
  ReactNode,
} from "react";
import { Helmet, HelmetProvider } from "react-helmet-async";
import { supabase } from "@/lib/supabaseClient";
import { logDatabaseError } from "@/lib/error-handler";

interface SEOData {
  meta_title: string;
  meta_description: string;
  meta_keywords: string;
  og_title: string;
  og_description: string;
  og_image: string;
  og_url: string;
  twitter_card: string;
  twitter_title: string;
  twitter_description: string;
  twitter_image: string;
  canonical_url: string;
  robots: string;
  schema_markup: any;
}

interface SEOContextType {
  seoData: SEOData;
  updateSEOData: (data: Partial<SEOData>) => void;
  isLoading: boolean;
}

const defaultSEOData: SEOData = {
  meta_title:
    "Nutritious Snack Box with Breakfast Bars and Delicious Chips | Gift A Snack (42 Count)",
  meta_description:
    "Get your 42-count nutritious snack box with breakfast bars and delicious chips. Perfect for gifting, office sharing, or personal enjoyment. Fast delivery, high-quality snacks.",
  meta_keywords:
    "snack box, breakfast bars, healthy snacks, gift box, nutritious snacks, office snacks, 42 count, delicious chips",
  og_title: "Nutritious Snack Box - 42 Premium Snacks | Gift A Snack",
  og_description:
    "Amazing variety of snacks! Perfect for office teams, college students, and gifts. Fresh & high-quality snacks with fast delivery.",
  og_image:
    "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=1200",
  og_url: "",
  twitter_card: "summary_large_image",
  twitter_title: "Nutritious Snack Box - 42 Premium Snacks",
  twitter_description:
    "Amazing variety of snacks! Perfect for office teams, college students, and gifts.",
  twitter_image:
    "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=1200",
  canonical_url: "",
  robots: "index, follow",
  schema_markup: {
    "@context": "https://schema.org/",
    "@type": "Product",
    name: "Nutritious Snack Box with Breakfast Bars and Delicious Chips",
    brand: { "@type": "Brand", name: "Gift-A-Snack" },
    description:
      "42-count nutritious snack box with breakfast bars and delicious chips",
    sku: "GAS-42-NUTRITIOUS",
    aggregateRating: {
      "@type": "AggregateRating",
      ratingValue: "4.6",
      reviewCount: "27",
    },
    offers: {
      "@type": "Offer",
      priceCurrency: "USD",
      price: "31.95",
      availability: "https://schema.org/InStock",
    },
  },
};

const SEOContext = createContext<SEOContextType | undefined>(undefined);

export function SEOProvider({ children }: { children: ReactNode }) {
  const [seoData, setSeoData] = useState<SEOData>(defaultSEOData);
  const [isLoading, setIsLoading] = useState(true);

  const loadSEOData = async () => {
    try {
      const { data, error } = await supabase
        .from("seo_settings")
        .select("*")
        .single();

      if (error) {
        if (error.code === "PGRST116" || error.code === "42P01") {
          console.info("SEO settings table not found, using default data");
        } else {
          logDatabaseError("Error loading SEO data", error);
        }
        setSeoData(defaultSEOData);
        return;
      }

      if (data) {
        // Map database data to our interface
        const mappedData: SEOData = {
          meta_title: data.meta_title || defaultSEOData.meta_title,
          meta_description:
            data.meta_description || defaultSEOData.meta_description,
          meta_keywords: data.meta_keywords || defaultSEOData.meta_keywords,
          og_title: data.og_title || defaultSEOData.og_title,
          og_description: data.og_description || defaultSEOData.og_description,
          og_image: data.og_image || defaultSEOData.og_image,
          og_url: data.og_url || defaultSEOData.og_url,
          twitter_card: data.twitter_card || defaultSEOData.twitter_card,
          twitter_title: data.twitter_title || defaultSEOData.twitter_title,
          twitter_description:
            data.twitter_description || defaultSEOData.twitter_description,
          twitter_image: data.twitter_image || defaultSEOData.twitter_image,
          canonical_url: data.canonical_url || defaultSEOData.canonical_url,
          robots: data.robots || defaultSEOData.robots,
          schema_markup: data.schema_markup || defaultSEOData.schema_markup,
        };
        setSeoData(mappedData);
      } else {
        setSeoData(defaultSEOData);
      }
    } catch (error) {
      logDatabaseError("Catch block - SEO data error", error);
      console.info("Using default SEO data due to database connection issue");
      setSeoData(defaultSEOData);
    } finally {
      setIsLoading(false);
    }
  };

  const updateSEOData = (newData: Partial<SEOData>) => {
    setSeoData((prev) => ({ ...prev, ...newData }));
  };

  useEffect(() => {
    loadSEOData();

    // Set up real-time subscription
    const channel = supabase
      .channel("seo_settings_changes")
      .on(
        "postgres_changes",
        {
          event: "*",
          schema: "public",
          table: "seo_settings",
        },
        (payload) => {
          console.log("SEO settings updated:", payload);
          if (payload.new) {
            const data = payload.new;
            const mappedData: SEOData = {
              meta_title: data.meta_title || defaultSEOData.meta_title,
              meta_description:
                data.meta_description || defaultSEOData.meta_description,
              meta_keywords: data.meta_keywords || defaultSEOData.meta_keywords,
              og_title: data.og_title || defaultSEOData.og_title,
              og_description:
                data.og_description || defaultSEOData.og_description,
              og_image: data.og_image || defaultSEOData.og_image,
              og_url: data.og_url || defaultSEOData.og_url,
              twitter_card: data.twitter_card || defaultSEOData.twitter_card,
              twitter_title: data.twitter_title || defaultSEOData.twitter_title,
              twitter_description:
                data.twitter_description || defaultSEOData.twitter_description,
              twitter_image: data.twitter_image || defaultSEOData.twitter_image,
              canonical_url: data.canonical_url || defaultSEOData.canonical_url,
              robots: data.robots || defaultSEOData.robots,
              schema_markup: data.schema_markup || defaultSEOData.schema_markup,
            };
            setSeoData(mappedData);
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
    <HelmetProvider>
      <SEOContext.Provider value={{ seoData, updateSEOData, isLoading }}>
        <Helmet>
          {/* Basic Meta Tags */}
          <title>{seoData.meta_title}</title>
          <meta name="description" content={seoData.meta_description} />
          <meta name="keywords" content={seoData.meta_keywords} />
          <meta name="robots" content={seoData.robots} />

          {/* Open Graph Tags */}
          <meta property="og:title" content={seoData.og_title} />
          <meta property="og:description" content={seoData.og_description} />
          <meta property="og:image" content={seoData.og_image} />
          <meta property="og:type" content="website" />
          {seoData.og_url && (
            <meta property="og:url" content={seoData.og_url} />
          )}

          {/* Twitter Card Tags */}
          <meta name="twitter:card" content={seoData.twitter_card} />
          <meta name="twitter:title" content={seoData.twitter_title} />
          <meta
            name="twitter:description"
            content={seoData.twitter_description}
          />
          <meta name="twitter:image" content={seoData.twitter_image} />

          {/* Canonical URL */}
          {seoData.canonical_url && (
            <link rel="canonical" href={seoData.canonical_url} />
          )}

          {/* Additional SEO Tags */}
          <meta
            name="viewport"
            content="width=device-width, initial-scale=1.0"
          />
          <meta httpEquiv="Content-Type" content="text/html; charset=utf-8" />
        </Helmet>
        {children}
      </SEOContext.Provider>
    </HelmetProvider>
  );
}

export function useSEO() {
  const context = useContext(SEOContext);
  if (context === undefined) {
    throw new Error("useSEO must be used within a SEOProvider");
  }
  return context;
}

// Hook for tracking events (placeholder for future tracking platforms)
export function useTracking() {
  const { seoData } = useSEO();

  const trackEvent = (eventName: string, parameters?: any) => {
    // Future: Add tracking platform integrations here
    console.log(`Track event: ${eventName}`, parameters);
  };

  const trackPurchase = (value: number, currency: string = "USD") => {
    trackEvent("Purchase", { value, currency });
  };

  const trackAddToCart = (contentName: string, value?: number) => {
    trackEvent("AddToCart", { content_name: contentName, value });
  };

  const trackViewContent = (
    contentName: string,
    contentType: string = "product",
  ) => {
    trackEvent("ViewContent", {
      content_name: contentName,
      content_type: contentType,
    });
  };

  return {
    trackEvent,
    trackPurchase,
    trackAddToCart,
    trackViewContent,
  };
}
