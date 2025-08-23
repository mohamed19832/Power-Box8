import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { supabase } from "@/lib/supabaseClient";
import {
  CheckCircle,
  XCircle,
  AlertCircle,
  Database,
  Wifi,
  WifiOff,
  Loader2,
} from "lucide-react";

interface DiagnosticResult {
  test: string;
  status: "success" | "error" | "warning" | "pending";
  message: string;
  details?: any;
}

export function DatabaseDiagnostics() {
  const [results, setResults] = useState<DiagnosticResult[]>([]);
  const [isRunning, setIsRunning] = useState(false);

  const addResult = (
    test: string,
    status: DiagnosticResult["status"],
    message: string,
    details?: any,
  ) => {
    setResults((prev) => {
      const filtered = prev.filter((r) => r.test !== test);
      return [...filtered, { test, status, message, details }];
    });
  };

  const runDiagnostics = async () => {
    setIsRunning(true);
    setResults([]);

    // Test 1: Basic Supabase Connection
    addResult("connection", "pending", "Testing Supabase connection...");
    try {
      const { data, error } = await supabase
        .from("information_schema.tables")
        .select("table_name")
        .limit(1);
      if (error) {
        addResult(
          "connection",
          "error",
          `Connection failed: ${error.message}`,
          error,
        );
      } else {
        addResult("connection", "success", "Supabase connection successful");
      }
    } catch (error) {
      addResult("connection", "error", `Connection exception: ${error}`, error);
    }

    // Test 2: Authentication Status
    addResult("auth", "pending", "Checking authentication...");
    try {
      const {
        data: { user },
        error,
      } = await supabase.auth.getUser();
      if (error) {
        addResult("auth", "warning", `Auth error: ${error.message}`, error);
      } else if (user) {
        addResult("auth", "success", `Authenticated as: ${user.email}`);
      } else {
        addResult("auth", "warning", "Not authenticated (using anon key)");
      }
    } catch (error) {
      addResult("auth", "error", `Auth exception: ${error}`, error);
    }

    // Test 3: Check Environment Variables
    addResult("env", "pending", "Checking environment variables...");
    const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
    const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

    if (!supabaseUrl || !supabaseKey) {
      addResult("env", "error", "Missing environment variables", {
        url: !!supabaseUrl,
        key: !!supabaseKey,
      });
    } else {
      addResult("env", "success", "Environment variables configured", {
        url: supabaseUrl.substring(0, 30) + "...",
        keyLength: supabaseKey.length,
      });
    }

    // Test 4: Check Required Tables
    const requiredTables = [
      "hero_section",
      "why_choose_section",
      "trust_section",
      "product_gallery",
      "product_popup",
      "exit_intent_popup",
      "offer_pricing",
      "footer",
      "seo_settings",
      "customer_reviews",
      "email_subscriptions",
    ];

    for (const tableName of requiredTables) {
      addResult(`table-${tableName}`, "pending", `Checking ${tableName}...`);

      try {
        const { data, error, count } = await supabase
          .from(tableName)
          .select("*", { count: "exact" })
          .limit(1);

        if (error) {
          addResult(
            `table-${tableName}`,
            "error",
            `Table error: ${error.message}`,
            error,
          );
        } else {
          addResult(
            `table-${tableName}`,
            "success",
            `Table exists (${count} records)`,
            { count, data },
          );
        }
      } catch (error) {
        addResult(
          `table-${tableName}`,
          "error",
          `Table exception: ${error}`,
          error,
        );
      }
    }

    // Test 5: Storage Bucket Test
    addResult("storage", "pending", "Checking storage bucket...");
    try {
      const { data, error } =
        await supabase.storage.getBucket("customer_reviews");
      if (error) {
        addResult(
          "storage",
          "error",
          `Storage bucket error: ${error.message}`,
          error,
        );
      } else {
        addResult("storage", "success", "customer_reviews bucket exists", data);
      }
    } catch (error) {
      addResult("storage", "error", `Storage exception: ${error}`, error);
    }

    // Test 6: RLS Policy Test
    addResult("rls", "pending", "Testing RLS policies...");
    try {
      // Try to select from a table that should be publicly readable
      const { data, error } = await supabase
        .from("hero_section")
        .select("id")
        .limit(1);

      if (error) {
        addResult("rls", "error", `RLS policy error: ${error.message}`, error);
      } else {
        addResult("rls", "success", "RLS policies allow read access");
      }
    } catch (error) {
      addResult("rls", "error", `RLS exception: ${error}`, error);
    }

    setIsRunning(false);
  };

  const getStatusIcon = (status: DiagnosticResult["status"]) => {
    switch (status) {
      case "success":
        return <CheckCircle className="h-4 w-4 text-green-600" />;
      case "error":
        return <XCircle className="h-4 w-4 text-red-600" />;
      case "warning":
        return <AlertCircle className="h-4 w-4 text-yellow-600" />;
      case "pending":
        return <Loader2 className="h-4 w-4 text-blue-600 animate-spin" />;
    }
  };

  const getStatusColor = (status: DiagnosticResult["status"]) => {
    switch (status) {
      case "success":
        return "border-green-200 bg-green-50";
      case "error":
        return "border-red-200 bg-red-50";
      case "warning":
        return "border-yellow-200 bg-yellow-50";
      case "pending":
        return "border-blue-200 bg-blue-50";
    }
  };

  const successCount = results.filter((r) => r.status === "success").length;
  const errorCount = results.filter((r) => r.status === "error").length;
  const warningCount = results.filter((r) => r.status === "warning").length;
  const totalTests = results.length;

  return (
    <Card className="w-full max-w-4xl mx-auto">
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          <Database className="h-5 w-5" />
          Database Diagnostics
        </CardTitle>
      </CardHeader>
      <CardContent className="space-y-4">
        {/* Test Summary */}
        {results.length > 0 && (
          <div className="grid grid-cols-4 gap-4">
            <div className="text-center p-3 bg-blue-50 rounded-lg">
              <div className="text-2xl font-bold text-blue-600">
                {totalTests}
              </div>
              <div className="text-sm text-blue-600">Total</div>
            </div>
            <div className="text-center p-3 bg-green-50 rounded-lg">
              <div className="text-2xl font-bold text-green-600">
                {successCount}
              </div>
              <div className="text-sm text-green-600">Success</div>
            </div>
            <div className="text-center p-3 bg-yellow-50 rounded-lg">
              <div className="text-2xl font-bold text-yellow-600">
                {warningCount}
              </div>
              <div className="text-sm text-yellow-600">Warnings</div>
            </div>
            <div className="text-center p-3 bg-red-50 rounded-lg">
              <div className="text-2xl font-bold text-red-600">
                {errorCount}
              </div>
              <div className="text-sm text-red-600">Errors</div>
            </div>
          </div>
        )}

        {/* Run Diagnostics Button */}
        <Button
          onClick={runDiagnostics}
          disabled={isRunning}
          className="w-full"
          size="lg"
        >
          {isRunning ? (
            <>
              <Loader2 className="h-4 w-4 mr-2 animate-spin" />
              Running Diagnostics...
            </>
          ) : (
            <>
              <Database className="h-4 w-4 mr-2" />
              Run Database Diagnostics
            </>
          )}
        </Button>

        {/* Results */}
        {results.length > 0 && (
          <div className="space-y-3">
            <h3 className="font-semibold text-lg">Diagnostic Results</h3>

            {/* Core Tests */}
            <div className="space-y-2">
              <h4 className="font-medium text-gray-700">
                Core Connection Tests
              </h4>
              {results
                .filter((r) =>
                  ["connection", "auth", "env", "storage", "rls"].includes(
                    r.test,
                  ),
                )
                .map((result) => (
                  <div
                    key={result.test}
                    className={`p-3 rounded-lg border-2 ${getStatusColor(result.status)}`}
                  >
                    <div className="flex items-center gap-3">
                      {getStatusIcon(result.status)}
                      <div className="flex-1">
                        <div className="font-medium text-sm">
                          {result.test.charAt(0).toUpperCase() +
                            result.test.slice(1)}{" "}
                          Test
                        </div>
                        <div className="text-sm text-gray-600">
                          {result.message}
                        </div>
                        {result.details && (
                          <details className="mt-2">
                            <summary className="text-xs text-gray-500 cursor-pointer">
                              Show Details
                            </summary>
                            <pre className="text-xs bg-gray-100 p-2 rounded mt-1 overflow-auto">
                              {JSON.stringify(result.details, null, 2)}
                            </pre>
                          </details>
                        )}
                      </div>
                    </div>
                  </div>
                ))}
            </div>

            {/* Table Tests */}
            <div className="space-y-2">
              <h4 className="font-medium text-gray-700">Database Tables</h4>
              {results
                .filter((r) => r.test.startsWith("table-"))
                .map((result) => (
                  <div
                    key={result.test}
                    className={`p-3 rounded-lg border ${getStatusColor(result.status).replace("border-2", "border")}`}
                  >
                    <div className="flex items-center gap-3">
                      {getStatusIcon(result.status)}
                      <div className="flex-1">
                        <div className="font-medium text-sm">
                          {result.test.replace("table-", "")}
                        </div>
                        <div className="text-sm text-gray-600">
                          {result.message}
                        </div>
                      </div>
                      <Badge
                        variant={
                          result.status === "success"
                            ? "default"
                            : "destructive"
                        }
                      >
                        {result.status}
                      </Badge>
                    </div>
                  </div>
                ))}
            </div>
          </div>
        )}

        {/* Connection Status Indicator */}
        <div className="flex items-center justify-center gap-2 mt-6 p-4 bg-gray-50 rounded-lg">
          {errorCount > 0 ? (
            <WifiOff className="h-5 w-5 text-red-600" />
          ) : successCount > 0 ? (
            <Wifi className="h-5 w-5 text-green-600" />
          ) : (
            <AlertCircle className="h-5 w-5 text-gray-400" />
          )}
          <span className="text-sm font-medium">
            {errorCount > 0
              ? "Database Connection Issues Detected"
              : successCount > 0
                ? "Database Connection Healthy"
                : "Run diagnostics to check database status"}
          </span>
        </div>
      </CardContent>
    </Card>
  );
}
