import {
  createContext,
  useContext,
  useEffect,
  useState,
  ReactNode,
} from "react";
import { supabase } from "@/lib/supabaseClient";
import { logDatabaseError } from "@/lib/error-handler";

interface TrustBadge {
  icon: string;
  text: string;
}

interface OfferPricingData {
  section_title: string;
  subtitle: string;
  current_price: number;
  original_price: number;
  discount_percentage: number;
  offer_image: string;
  features: string[];
  cta_text: string;
  cta_link: string;
  trust_badges: TrustBadge[];
}

interface OfferPricingContextType {
  offerPricingData: OfferPricingData;
  updateOfferPricingData: (data: Partial<OfferPricingData>) => void;
  isLoading: boolean;
}

const defaultOfferPricingData: OfferPricingData = {
  section_title: "Ready to Fuel Your Day?",
  subtitle: "Get your 42-count nutritious snack box today!",
  current_price: 31.95,
  original_price: 42.99,
  discount_percentage: 25,
  offer_image:
    "https://cdn.builder.io/api/v1/image/assets%2F84282e2d620247d2b8d8845fda2c790e%2F79d471e5bc56457eb2c3b1c3eb6586ae?format=webp&width=800",
  features: [
    "42 premium snacks included",
    "Fresh & high-quality snacks from top brands",
    "Perfect for gifting or office sharing",
    "Fast & reliable delivery nationwide",
    "Greeting card included",
  ],
  cta_text: "Get Your Snack Box Now",
  cta_link:
    "https://www.walmart.com/ip/Healthy-Snack-Box-Tasty-Nutrient-Rich-Variety-42-Count-by-Gift-A-Snack/14479818419",
  trust_badges: [
    { icon: "Shield", text: "Secure Payment" },
    { icon: "Truck", text: "Fast Shipping" },
    { icon: "BadgeCheck", text: "Satisfaction Guaranteed" },
  ],
};

const OfferPricingContext = createContext<OfferPricingContextType | undefined>(
  undefined,
);

export function OfferPricingProvider({ children }: { children: ReactNode }) {
  const [offerPricingData, setOfferPricingData] = useState<OfferPricingData>(
    defaultOfferPricingData,
  );
  const [isLoading, setIsLoading] = useState(true);

  const loadOfferPricingData = async () => {
    try {
      const { data, error } = await supabase
        .from("offer_pricing")
        .select("*")
        .single();

      if (error) {
        if (error.code === "PGRST116" || error.code === "42P01") {
          console.info("Offer pricing table not found, using default data");
        } else {
          logDatabaseError("Error loading offer pricing data", error);
        }
        setOfferPricingData(defaultOfferPricingData);
        return;
      }

      if (data) {
        // Map database data to our interface
        const mappedData: OfferPricingData = {
          section_title:
            data.section_title || defaultOfferPricingData.section_title,
          subtitle: data.subtitle || defaultOfferPricingData.subtitle,
          current_price:
            data.current_price || defaultOfferPricingData.current_price,
          original_price:
            data.original_price || defaultOfferPricingData.original_price,
          discount_percentage:
            data.discount_percentage ||
            defaultOfferPricingData.discount_percentage,
          offer_image: data.offer_image || defaultOfferPricingData.offer_image,
          features: Array.isArray(data.features)
            ? data.features
            : defaultOfferPricingData.features,
          cta_text: data.cta_text || defaultOfferPricingData.cta_text,
          cta_link: data.cta_link || defaultOfferPricingData.cta_link,
          trust_badges: Array.isArray(data.trust_badges)
            ? data.trust_badges
            : defaultOfferPricingData.trust_badges,
        };
        setOfferPricingData(mappedData);
      } else {
        setOfferPricingData(defaultOfferPricingData);
      }
    } catch (error) {
      logDatabaseError("Catch block - offer pricing error", error);
      console.info(
        "Using default offer pricing data due to database connection issue",
      );
      setOfferPricingData(defaultOfferPricingData);
    } finally {
      setIsLoading(false);
    }
  };

  const updateOfferPricingData = (newData: Partial<OfferPricingData>) => {
    setOfferPricingData((prev) => ({ ...prev, ...newData }));
  };

  useEffect(() => {
    loadOfferPricingData();

    // Set up real-time subscription
    const channel = supabase
      .channel("offer_pricing_changes")
      .on(
        "postgres_changes",
        {
          event: "*",
          schema: "public",
          table: "offer_pricing",
        },
        (payload) => {
          console.log("Offer pricing updated:", payload);
          if (payload.new) {
            const data = payload.new;
            const mappedData: OfferPricingData = {
              section_title:
                data.section_title || defaultOfferPricingData.section_title,
              subtitle: data.subtitle || defaultOfferPricingData.subtitle,
              current_price:
                data.current_price || defaultOfferPricingData.current_price,
              original_price:
                data.original_price || defaultOfferPricingData.original_price,
              discount_percentage:
                data.discount_percentage ||
                defaultOfferPricingData.discount_percentage,
              offer_image:
                data.offer_image || defaultOfferPricingData.offer_image,
              features: Array.isArray(data.features)
                ? data.features
                : defaultOfferPricingData.features,
              cta_text: data.cta_text || defaultOfferPricingData.cta_text,
              cta_link: data.cta_link || defaultOfferPricingData.cta_link,
              trust_badges: Array.isArray(data.trust_badges)
                ? data.trust_badges
                : defaultOfferPricingData.trust_badges,
            };
            setOfferPricingData(mappedData);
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
    <OfferPricingContext.Provider
      value={{ offerPricingData, updateOfferPricingData, isLoading }}
    >
      {children}
    </OfferPricingContext.Provider>
  );
}

export function useOfferPricing() {
  const context = useContext(OfferPricingContext);
  if (context === undefined) {
    throw new Error(
      "useOfferPricing must be used within a OfferPricingProvider",
    );
  }
  return context;
}
