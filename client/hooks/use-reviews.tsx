import {
  createContext,
  useContext,
  useEffect,
  useState,
  ReactNode,
} from "react";
import { supabase } from "@/lib/supabaseClient";
import { logDatabaseError } from "@/lib/error-handler";

interface CustomerReview {
  name: string;
  rating: number;
  comment: string;
  date: string;
  verified: boolean;
  image: string;
  location?: string;
}

interface ReviewsData {
  section_title: string;
  overall_rating: number;
  total_reviews: number;
  reviews: CustomerReview[];
}

interface ReviewsContextType {
  reviewsData: ReviewsData;
  updateReviewsData: (data: Partial<ReviewsData>) => void;
  isLoading: boolean;
}

const defaultReviewsData: ReviewsData = {
  section_title: "What Our Customers Say",
  overall_rating: 4.6,
  total_reviews: 27,
  reviews: [
    {
      name: "Sarah M.",
      rating: 5,
      comment:
        "Amazing variety! Perfect for our office team. Everyone loved the selection of snacks.",
      date: "2 weeks ago",
      verified: true,
      image: "",
      location: "New York, NY",
    },
    {
      name: "Mike D.",
      rating: 5,
      comment:
        "Great gift idea! Sent this to my college son and he was thrilled with all the different snacks.",
      date: "1 month ago",
      verified: true,
      image: "",
      location: "California, CA",
    },
    {
      name: "Lisa K.",
      rating: 4,
      comment:
        "Good quality snacks and fast delivery. Would definitely order again.",
      date: "3 weeks ago",
      verified: true,
      image: "",
      location: "Texas, TX",
    },
    {
      name: "James T.",
      rating: 5,
      comment:
        "Excellent quality and presentation. The packaging is beautiful and the snacks are fresh and delicious.",
      date: "1 week ago",
      verified: true,
      image: "",
      location: "Florida, FL",
    },
    {
      name: "Emily R.",
      rating: 5,
      comment:
        "Perfect for our company break room! Everyone keeps asking where we got these amazing snacks.",
      date: "5 days ago",
      verified: true,
      image: "",
      location: "Illinois, IL",
    },
    {
      name: "David C.",
      rating: 4,
      comment:
        "Great variety and fast shipping. My kids love the breakfast bars and I enjoy the healthier options.",
      date: "4 days ago",
      verified: true,
      image: "",
      location: "Washington, WA",
    },
  ],
};

// Safe merge function that preserves structure
function safelyMergeReviewsData(
  defaultData: ReviewsData,
  dbData: any,
): ReviewsData {
  if (!dbData || typeof dbData !== "object") {
    return defaultData;
  }

  return {
    section_title: dbData.section_title || defaultData.section_title,
    overall_rating:
      typeof dbData.overall_rating === "number"
        ? dbData.overall_rating
        : defaultData.overall_rating,
    total_reviews:
      typeof dbData.total_reviews === "number"
        ? dbData.total_reviews
        : defaultData.total_reviews,
    reviews: Array.isArray(dbData.reviews)
      ? dbData.reviews
      : defaultData.reviews,
  };
}

const ReviewsContext = createContext<ReviewsContextType | undefined>(undefined);

export function ReviewsProvider({ children }: { children: ReactNode }) {
  const [reviewsData, setReviewsData] =
    useState<ReviewsData>(defaultReviewsData);
  const [isLoading, setIsLoading] = useState(true);

  const loadReviewsData = async () => {
    try {
      const { data, error } = await supabase
        .from("customer_reviews")
        .select("*")
        .single();

      if (error) {
        if (error.code === "PGRST116" || error.code === "42P01") {
          console.info("Customer reviews table not found, using default data");
        } else {
          logDatabaseError("Error loading reviews data", error);
        }
        setReviewsData(defaultReviewsData);
        return;
      }

      if (data) {
        // Map database data to our interface
        const mappedData = safelyMergeReviewsData(defaultReviewsData, data);
        setReviewsData(mappedData);
      } else {
        setReviewsData(defaultReviewsData);
      }
    } catch (error) {
      logDatabaseError("Catch block - reviews error", error);
      console.info(
        "Using default reviews data due to database connection issue",
      );
      setReviewsData(defaultReviewsData);
    } finally {
      setIsLoading(false);
    }
  };

  const updateReviewsData = (newData: Partial<ReviewsData>) => {
    setReviewsData((prev) => {
      // Safe update that preserves structure
      return {
        section_title: newData.section_title ?? prev.section_title,
        overall_rating: newData.overall_rating ?? prev.overall_rating,
        total_reviews: newData.total_reviews ?? prev.total_reviews,
        reviews: Array.isArray(newData.reviews)
          ? newData.reviews
          : prev.reviews,
      };
    });
  };

  useEffect(() => {
    loadReviewsData();

    // Set up real-time subscription
    const channel = supabase
      .channel("customer_reviews_changes")
      .on(
        "postgres_changes",
        {
          event: "*",
          schema: "public",
          table: "customer_reviews",
        },
        (payload) => {
          console.log("Customer reviews updated:", payload);
          if (payload.new) {
            const mappedData = safelyMergeReviewsData(
              defaultReviewsData,
              payload.new,
            );
            setReviewsData(mappedData);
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
    <ReviewsContext.Provider
      value={{ reviewsData, updateReviewsData, isLoading }}
    >
      {children}
    </ReviewsContext.Provider>
  );
}

export function useReviews() {
  const context = useContext(ReviewsContext);
  if (context === undefined) {
    throw new Error("useReviews must be used within a ReviewsProvider");
  }
  return context;
}
