import {
  createContext,
  useContext,
  useEffect,
  useState,
  ReactNode,
} from "react";
import { supabase } from "@/lib/supabaseClient";
import { logDatabaseError } from "@/lib/error-handler";

interface TrustElement {
  title: string;
  description: string;
  icon: string;
  rating?: number;
  reviews_count?: number;
  link?: string;
}

interface Guarantee {
  title: string;
  description: string;
  icon: string;
}

interface TrustData {
  section_title: string;
  trust_elements: TrustElement[];
  guarantees: Guarantee[];
  certifications: any[];
}

interface TrustContextType {
  trustData: TrustData;
  updateTrustData: (data: Partial<TrustData>) => void;
  isLoading: boolean;
}

const defaultTrustData: TrustData = {
  section_title: "Why Trust Us",
  trust_elements: [
    {
      title: "Pro Seller",
      description: "4.75 star rating with 570+ reviews",
      icon: "Star",
      rating: 4.75,
      reviews_count: 570,
    },
    {
      title: "Official Walmart Seller",
      description: "Secure checkout and fast delivery",
      icon: "BadgeCheck",
      link: "https://walmart.com",
    },
  ],
  guarantees: [
    {
      title: "Free 90-Day Returns",
      description: "Shop with confidence - easy returns",
      icon: "Shield",
    },
    {
      title: "Satisfaction Guaranteed",
      description: "100% money back guarantee",
      icon: "CheckCircle",
    },
  ],
  certifications: [],
};

// Safe merge function that preserves nested object structure
function safelyMergeTrustData(defaultData: TrustData, dbData: any): TrustData {
  if (!dbData || typeof dbData !== "object") {
    return defaultData;
  }

  return {
    section_title: dbData.section_title || defaultData.section_title,
    trust_elements: Array.isArray(dbData.trust_elements)
      ? dbData.trust_elements
      : defaultData.trust_elements,
    guarantees: Array.isArray(dbData.guarantees)
      ? dbData.guarantees
      : defaultData.guarantees,
    certifications: Array.isArray(dbData.certifications)
      ? dbData.certifications
      : defaultData.certifications,
  };
}

const TrustContext = createContext<TrustContextType | undefined>(undefined);

export function TrustProvider({ children }: { children: ReactNode }) {
  const [trustData, setTrustData] = useState<TrustData>(defaultTrustData);
  const [isLoading, setIsLoading] = useState(true);

  const loadTrustData = async () => {
    try {
      const { data, error } = await supabase
        .from("trust_section")
        .select("*")
        .single();

      if (error) {
        if (error.code === "PGRST116" || error.code === "42P01") {
          console.info("Trust section table not found, using default data");
        } else {
          logDatabaseError("Error loading trust data", error);
        }
        setTrustData(defaultTrustData);
        return;
      }

      if (data) {
        // Map database data to our interface
        const mappedData = safelyMergeTrustData(defaultTrustData, data);
        setTrustData(mappedData);
      } else {
        setTrustData(defaultTrustData);
      }
    } catch (error) {
      logDatabaseError("Catch block - trust data error", error);
      console.info("Using default trust data due to database connection issue");
      setTrustData(defaultTrustData);
    } finally {
      setIsLoading(false);
    }
  };

  const updateTrustData = (newData: Partial<TrustData>) => {
    setTrustData((prev) => {
      // Safe update that preserves structure
      return {
        section_title: newData.section_title ?? prev.section_title,
        trust_elements: Array.isArray(newData.trust_elements)
          ? newData.trust_elements
          : prev.trust_elements,
        guarantees: Array.isArray(newData.guarantees)
          ? newData.guarantees
          : prev.guarantees,
        certifications: Array.isArray(newData.certifications)
          ? newData.certifications
          : prev.certifications,
      };
    });
  };

  useEffect(() => {
    loadTrustData();

    // Set up real-time subscription
    const channel = supabase
      .channel("trust_section_changes")
      .on(
        "postgres_changes",
        {
          event: "*",
          schema: "public",
          table: "trust_section",
        },
        (payload) => {
          console.log("Trust section updated:", payload);
          if (payload.new) {
            const mappedData = safelyMergeTrustData(
              defaultTrustData,
              payload.new,
            );
            setTrustData(mappedData);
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
    <TrustContext.Provider value={{ trustData, updateTrustData, isLoading }}>
      {children}
    </TrustContext.Provider>
  );
}

export function useTrust() {
  const context = useContext(TrustContext);
  if (context === undefined) {
    throw new Error("useTrust must be used within a TrustProvider");
  }
  return context;
}
