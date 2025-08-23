import {
  createContext,
  useContext,
  useEffect,
  useState,
  ReactNode,
} from "react";
import { supabase } from "@/lib/supabaseClient";
import { logDatabaseError } from "@/lib/error-handler";

interface WhyChooseFeature {
  title: string;
  description: string;
  icon: string;
  image: string;
  color: string;
}

interface WhyChooseData {
  section_title: string;
  features: WhyChooseFeature[];
}

interface WhyChooseContextType {
  whyChooseData: WhyChooseData;
  updateWhyChooseData: (data: Partial<WhyChooseData>) => void;
  isLoading: boolean;
}

const defaultWhyChooseData: WhyChooseData = {
  section_title: "Why Choose Our Nutritious Snack Box?",
  features: [
    {
      title: "Variety of Snacks",
      description:
        "Perfect mix of breakfast bars and savory snacks for any time of day",
      icon: "Package",
      image:
        "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F4d9abe9f679440fcb3470285697707f4?format=webp&width=800",
      color: "blue",
    },
    {
      title: "High-End Packaging",
      description:
        "Attractive and professional packaging that makes a great impression",
      icon: "Gift",
      image:
        "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F6305c43f8b6449fc8926c50b002e25fe?format=webp&width=800",
      color: "purple",
    },
    {
      title: "Grab-and-Go Convenience",
      description: "Individually packaged snacks perfect for busy lifestyles",
      icon: "Zap",
      image:
        "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F26b950db7e9644baa7113c5a0046d0fa?format=webp&width=800",
      color: "green",
    },
    {
      title: "Suitable for All Ages",
      description: "Perfect for adults, teens, and college students alike",
      icon: "Users",
      image:
        "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2Fa7c068e933744309b8f41ed0726156a2?format=webp&width=800",
      color: "orange",
    },
    {
      title: "Heartwarming Greeting Card",
      description: "Comes with a special greeting card to show you care",
      icon: "Heart",
      image:
        "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F19d8d6717d2a4dc6b633c9494573527a?format=webp&width=800",
      color: "red",
    },
    {
      title: "42 Count Value",
      description: "Generous quantity ensuring lasting satisfaction and value",
      icon: "BadgeCheck",
      image:
        "https://cdn.builder.io/api/v1/image/assets%2F79b7dfd5cb0f4ca0b96e836c27c6ef40%2F74bff8b15ba640b1acf1428f6b9b71b9?format=webp&width=800",
      color: "indigo",
    },
  ],
};

const WhyChooseContext = createContext<WhyChooseContextType | undefined>(
  undefined,
);

export function WhyChooseProvider({ children }: { children: ReactNode }) {
  const [whyChooseData, setWhyChooseData] =
    useState<WhyChooseData>(defaultWhyChooseData);
  const [isLoading, setIsLoading] = useState(true);

  const loadWhyChooseData = async () => {
    try {
      const { data, error } = await supabase
        .from("why_choose_section")
        .select("*")
        .single();

      if (error) {
        if (error.code === "PGRST116" || error.code === "42P01") {
          console.info(
            "Why choose section table not found, using default data",
          );
        } else {
          logDatabaseError("Error loading why choose data", error);
        }
        setWhyChooseData(defaultWhyChooseData);
        return;
      }

      if (data) {
        // Map database data to our interface
        const mappedData: WhyChooseData = {
          section_title:
            data.section_title || defaultWhyChooseData.section_title,
          features: Array.isArray(data.features)
            ? data.features
            : defaultWhyChooseData.features,
        };
        setWhyChooseData(mappedData);
      } else {
        setWhyChooseData(defaultWhyChooseData);
      }
    } catch (error) {
      logDatabaseError("Catch block - why choose data error", error);
      console.info(
        "Using default why choose data due to database connection issue",
      );
      setWhyChooseData(defaultWhyChooseData);
    } finally {
      setIsLoading(false);
    }
  };

  const updateWhyChooseData = (newData: Partial<WhyChooseData>) => {
    setWhyChooseData((prev) => ({
      section_title: newData.section_title ?? prev.section_title,
      features: Array.isArray(newData.features)
        ? newData.features
        : prev.features,
    }));
  };

  useEffect(() => {
    loadWhyChooseData();

    // Set up real-time subscription
    const channel = supabase
      .channel("why_choose_section_changes")
      .on(
        "postgres_changes",
        {
          event: "*",
          schema: "public",
          table: "why_choose_section",
        },
        (payload) => {
          console.log("Why choose section updated:", payload);
          if (payload.new) {
            const mappedData: WhyChooseData = {
              section_title:
                payload.new.section_title || defaultWhyChooseData.section_title,
              features: Array.isArray(payload.new.features)
                ? payload.new.features
                : defaultWhyChooseData.features,
            };
            setWhyChooseData(mappedData);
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
    <WhyChooseContext.Provider
      value={{ whyChooseData, updateWhyChooseData, isLoading }}
    >
      {children}
    </WhyChooseContext.Provider>
  );
}

export function useWhyChoose() {
  const context = useContext(WhyChooseContext);
  if (context === undefined) {
    throw new Error("useWhyChoose must be used within a WhyChooseProvider");
  }
  return context;
}
