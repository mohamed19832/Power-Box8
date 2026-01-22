import {
  createContext,
  useContext,
  useEffect,
  useState,
  ReactNode,
} from "react";
import { supabase } from "@/lib/supabaseClient";
import { logDatabaseError } from "@/lib/error-handler";
import { useRealTimeSync } from "./use-data-sync";

interface HeroData {
  headline: string;
  description: string;
  background_image: string;
  primary_cta_text: string;
  primary_cta_link: string;
  secondary_cta_text: string;
  secondary_cta_link: string;
  price: number;
  rating: number;
  reviews_count: number;
  features: string[];
}

interface HeroContextType {
  heroData: HeroData;
  updateHeroData: (data: Partial<HeroData>) => void;
  isLoading: boolean;
}

const defaultHeroData: HeroData = {
  headline:
    "Nutritious Snack Box with Breakfast Bars and Delicious Chips | Gift A Snack (42 Count)",
  description:
    "Get your 42-count nutritious snack box with breakfast bars and delicious chips. Perfect for gifting, office sharing, or personal enjoyment.",
  background_image:
    "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=800",
  primary_cta_text: "View Product Details",
  primary_cta_link:
    "https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419",
  secondary_cta_text: "Learn More About This Product",
  secondary_cta_link: "#features",
  price: 31.95,
  rating: 4.6,
  reviews_count: 23,
  features: [
    "Fresh & high-quality snacks",
    "Walmart+ offer eligible",
    "Fast & reliable delivery",
    "Limited stock available",
  ],
};

const HeroContext = createContext<HeroContextType | undefined>(undefined);

export function HeroProvider({ children }: { children: ReactNode }) {
  const [heroData, setHeroData] = useState<HeroData>(defaultHeroData);
  const [isLoading, setIsLoading] = useState(true);

  const loadHeroData = async () => {
    try {
      const { data, error } = await supabase
        .from("hero_section")
        .select("*")
        .single();

      if (error) {
        if (error.code === "PGRST116" || error.code === "42P01") {
          console.info("Hero section table not found, using default data");
        } else {
          logDatabaseError("Error loading hero data", error);
        }
        setHeroData(defaultHeroData);
        return;
      }

      if (data) {
        // Map database columns to our interface
        const mappedData: HeroData = {
          headline: data.headline || defaultHeroData.headline,
          description: data.description || defaultHeroData.description,
          background_image:
            data.background_image || defaultHeroData.background_image,
          primary_cta_text:
            data.primary_cta_text || defaultHeroData.primary_cta_text,
          primary_cta_link:
            data.primary_cta_link || defaultHeroData.primary_cta_link,
          secondary_cta_text:
            data.secondary_cta_text || defaultHeroData.secondary_cta_text,
          secondary_cta_link:
            data.secondary_cta_link || defaultHeroData.secondary_cta_link,
          price: data.price || defaultHeroData.price,
          rating: data.rating || defaultHeroData.rating,
          reviews_count: data.reviews_count || defaultHeroData.reviews_count,
          features: Array.isArray(data.features)
            ? data.features
            : defaultHeroData.features,
        };
        setHeroData(mappedData);
      } else {
        setHeroData(defaultHeroData);
      }
    } catch (error) {
      logDatabaseError("Catch block - hero data error", error);
      console.info("Using default hero data due to database connection issue");
      setHeroData(defaultHeroData);
    } finally {
      setIsLoading(false);
    }
  };

  const updateHeroData = (newData: Partial<HeroData>) => {
    const updatedData = { ...heroData, ...newData };
    setHeroData(updatedData);
    return updatedData;
  };

  // Real-time sync for updates from admin panel
  useRealTimeSync("hero_section", (payload) => {
    if (payload.new) {
      console.log("Real-time hero update received:", payload.new);
      const data = payload.new;
      const mappedData: HeroData = {
        headline: data.headline || defaultHeroData.headline,
        description: data.description || defaultHeroData.description,
        background_image:
          data.background_image || defaultHeroData.background_image,
        primary_cta_text:
          data.primary_cta_text || defaultHeroData.primary_cta_text,
        primary_cta_link:
          data.primary_cta_link || defaultHeroData.primary_cta_link,
        secondary_cta_text:
          data.secondary_cta_text || defaultHeroData.secondary_cta_text,
        secondary_cta_link:
          data.secondary_cta_link || defaultHeroData.secondary_cta_link,
        price: data.price || defaultHeroData.price,
        rating: data.rating || defaultHeroData.rating,
        reviews_count: data.reviews_count || defaultHeroData.reviews_count,
        features: Array.isArray(data.features)
          ? data.features
          : defaultHeroData.features,
      };
      setHeroData(mappedData);
    }
  });

  useEffect(() => {
    loadHeroData();
  }, []);

  return (
    <HeroContext.Provider value={{ heroData, updateHeroData, isLoading }}>
      {children}
    </HeroContext.Provider>
  );
}

export function useHero() {
  const context = useContext(HeroContext);
  if (context === undefined) {
    throw new Error("useHero must be used within a HeroProvider");
  }
  return context;
}
