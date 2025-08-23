import { useState, useEffect } from "react";
import { AlertCircle, CheckCircle, WifiOff, Loader2 } from "lucide-react";
import { supabase } from "@/lib/supabaseClient";

interface ConnectivityStatus {
  isConnected: boolean;
  isLoading: boolean;
  error?: string;
  tableStatus: { [key: string]: boolean };
}

export function DatabaseConnectivityCheck() {
  const [status, setStatus] = useState<ConnectivityStatus>({
    isConnected: false,
    isLoading: true,
    tableStatus: {},
  });

  const checkConnectivity = async () => {
    setStatus((prev) => ({ ...prev, isLoading: true }));

    try {
      // Quick connectivity test
      const { data, error } = await supabase
        .from("hero_section")
        .select("id")
        .limit(1);

      if (error) {
        setStatus({
          isConnected: false,
          isLoading: false,
          error: error.message,
          tableStatus: {},
        });
        return;
      }

      // If basic connection works, check key tables
      const tables = ["hero_section", "customer_reviews", "trust_section"];
      const tableStatus: { [key: string]: boolean } = {};

      for (const table of tables) {
        try {
          const { error: tableError } = await supabase
            .from(table)
            .select("id")
            .limit(1);
          tableStatus[table] = !tableError;
        } catch {
          tableStatus[table] = false;
        }
      }

      setStatus({
        isConnected: true,
        isLoading: false,
        tableStatus,
      });
    } catch (error) {
      setStatus({
        isConnected: false,
        isLoading: false,
        error: error instanceof Error ? error.message : "Connection failed",
        tableStatus: {},
      });
    }
  };

  useEffect(() => {
    checkConnectivity();
  }, []);

  if (status.isLoading) {
    return (
      <div className="fixed bottom-4 right-4 bg-blue-100 border border-blue-300 rounded-lg p-3 shadow-lg">
        <div className="flex items-center gap-2 text-blue-700">
          <Loader2 className="h-4 w-4 animate-spin" />
          <span className="text-sm">Checking database...</span>
        </div>
      </div>
    );
  }

  if (!status.isConnected) {
    return (
      <div className="fixed bottom-4 right-4 bg-red-100 border border-red-300 rounded-lg p-3 shadow-lg max-w-sm">
        <div className="flex items-start gap-2 text-red-700">
          <WifiOff className="h-4 w-4 mt-0.5 flex-shrink-0" />
          <div>
            <div className="text-sm font-medium">
              Database Connection Issues
            </div>
            <div className="text-xs text-red-600 mt-1">
              {status.error || "Unable to connect to database"}
            </div>
            <button
              onClick={checkConnectivity}
              className="text-xs text-red-800 underline mt-1 hover:no-underline"
            >
              Retry
            </button>
            <div className="text-xs text-red-600 mt-1">
              Admin:{" "}
              <a href="/admin/database-diagnostics" className="underline">
                Run Diagnostics
              </a>
            </div>
          </div>
        </div>
      </div>
    );
  }

  const failedTables = Object.entries(status.tableStatus).filter(
    ([, success]) => !success,
  );

  if (failedTables.length > 0) {
    return (
      <div className="fixed bottom-4 right-4 bg-yellow-100 border border-yellow-300 rounded-lg p-3 shadow-lg max-w-sm">
        <div className="flex items-start gap-2 text-yellow-700">
          <AlertCircle className="h-4 w-4 mt-0.5 flex-shrink-0" />
          <div>
            <div className="text-sm font-medium">Database Issues Detected</div>
            <div className="text-xs text-yellow-600 mt-1">
              {failedTables.length} table(s) not accessible
            </div>
            <button
              onClick={checkConnectivity}
              className="text-xs text-yellow-800 underline mt-1 hover:no-underline"
            >
              Retry
            </button>
            <div className="text-xs text-yellow-600 mt-1">
              Admin:{" "}
              <a href="/admin/database-diagnostics" className="underline">
                Run Diagnostics
              </a>
            </div>
          </div>
        </div>
      </div>
    );
  }

  // Only show success briefly, then hide
  return (
    <div className="fixed bottom-4 right-4 bg-green-100 border border-green-300 rounded-lg p-3 shadow-lg opacity-75">
      <div className="flex items-center gap-2 text-green-700">
        <CheckCircle className="h-4 w-4" />
        <span className="text-sm">Database Connected</span>
      </div>
    </div>
  );
}
