import {
  createContext,
  useContext,
  useEffect,
  useState,
  ReactNode,
} from "react";
import { supabase } from "@/lib/supabaseClient";
import { logDatabaseError } from "@/lib/error-handler";

interface SocialLink {
  name: string;
  url: string;
  icon: string;
}

interface FooterLink {
  title: string;
  url: string;
}

interface ContactInfo {
  email?: string;
  phone?: string;
  address?: string;
}

interface FooterData {
  copyright_text: string;
  social_links: SocialLink[];
  footer_links: FooterLink[];
  newsletter_text: string;
  newsletter_placeholder: string;
  contact_info: ContactInfo;
}

interface FooterContextType {
  footerData: FooterData;
  updateFooterData: (data: Partial<FooterData>) => void;
  isLoading: boolean;
}

const defaultFooterData: FooterData = {
  copyright_text: "© 2024 Gift A Snack. All rights reserved.",
  social_links: [
    { name: "Facebook", url: "https://facebook.com", icon: "Facebook" },
    { name: "Instagram", url: "https://instagram.com", icon: "Instagram" },
    { name: "Twitter", url: "https://twitter.com", icon: "Twitter" },
    { name: "YouTube", url: "https://youtube.com", icon: "Youtube" },
    { name: "TikTok", url: "https://tiktok.com", icon: "TikTok" },
  ],
  footer_links: [
    { title: "About", url: "/about" },
    { title: "Contact", url: "/contact" },
    { title: "Privacy Policy", url: "/privacy" },
    { title: "Terms of Service", url: "/terms" },
  ],
  newsletter_text: "Subscribe to our newsletter for exclusive offers",
  newsletter_placeholder: "Enter your email address",
  contact_info: {
    email: "support@giftasnack.com",
    phone: "+1 (555) 123-4567",
    address: "123 Snack Street, Food City, FC 12345",
  },
};

const FooterContext = createContext<FooterContextType | undefined>(undefined);

export function FooterProvider({ children }: { children: ReactNode }) {
  const [footerData, setFooterData] = useState<FooterData>(defaultFooterData);
  const [isLoading, setIsLoading] = useState(true);

  const loadFooterData = async () => {
    try {
      const { data, error } = await supabase
        .from("footer")
        .select("*")
        .single();

      if (error) {
        if (error.code === "PGRST116" || error.code === "42P01") {
          console.info("Footer table not found, using default data");
        } else {
          logDatabaseError("Error loading footer data", error);
        }
        setFooterData(defaultFooterData);
        return;
      }

      if (data) {
        // Map database data to our interface
        const mappedData: FooterData = {
          copyright_text:
            data.copyright_text || defaultFooterData.copyright_text,
          social_links: Array.isArray(data.social_links)
            ? data.social_links
            : defaultFooterData.social_links,
          footer_links: Array.isArray(data.footer_links)
            ? data.footer_links
            : defaultFooterData.footer_links,
          newsletter_text:
            data.newsletter_text || defaultFooterData.newsletter_text,
          newsletter_placeholder:
            data.newsletter_placeholder ||
            defaultFooterData.newsletter_placeholder,
          contact_info: data.contact_info || defaultFooterData.contact_info,
        };
        setFooterData(mappedData);
      } else {
        setFooterData(defaultFooterData);
      }
    } catch (error) {
      logDatabaseError("Catch block - footer error", error);
      console.info(
        "Using default footer data due to database connection issue",
      );
      setFooterData(defaultFooterData);
    } finally {
      setIsLoading(false);
    }
  };

  const updateFooterData = (newData: Partial<FooterData>) => {
    setFooterData((prev) => ({ ...prev, ...newData }));
  };

  useEffect(() => {
    loadFooterData();

    // Set up real-time subscription
    const channel = supabase
      .channel("footer_changes")
      .on(
        "postgres_changes",
        {
          event: "*",
          schema: "public",
          table: "footer",
        },
        (payload) => {
          console.log("Footer updated:", payload);
          if (payload.new) {
            const data = payload.new;
            const mappedData: FooterData = {
              copyright_text:
                data.copyright_text || defaultFooterData.copyright_text,
              social_links: Array.isArray(data.social_links)
                ? data.social_links
                : defaultFooterData.social_links,
              footer_links: Array.isArray(data.footer_links)
                ? data.footer_links
                : defaultFooterData.footer_links,
              newsletter_text:
                data.newsletter_text || defaultFooterData.newsletter_text,
              newsletter_placeholder:
                data.newsletter_placeholder ||
                defaultFooterData.newsletter_placeholder,
              contact_info: data.contact_info || defaultFooterData.contact_info,
            };
            setFooterData(mappedData);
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
    <FooterContext.Provider value={{ footerData, updateFooterData, isLoading }}>
      {children}
    </FooterContext.Provider>
  );
}

export function useFooter() {
  const context = useContext(FooterContext);
  if (context === undefined) {
    throw new Error("useFooter must be used within a FooterProvider");
  }
  return context;
}
