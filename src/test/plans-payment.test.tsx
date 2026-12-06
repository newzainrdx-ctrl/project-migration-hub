import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { Route } from "@/routes/_reader/plans";
import type { ReactNode } from "react";

const mocks = vi.hoisted(() => ({ checkout: vi.fn(), sync: vi.fn(), account: { id: "reader-1" } }));
const planId = "a93730b1-4e77-44b3-aa68-d0ab1e48c75a";

vi.mock("@tanstack/react-start", () => ({ useServerFn: (fn: unknown) => fn }));
vi.mock("@tanstack/react-router", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@tanstack/react-router")>()),
  Link: ({ children, to }: { children: ReactNode; to: string }) => <a href={to}>{children}</a>,
}));
vi.mock("@/lib/getpay.functions", () => ({
  startGetPayCheckout: mocks.checkout,
  syncMyGetPayPayments: mocks.sync,
}));
vi.mock("@/integrations/supabase/client", () => ({ supabase: {} }));
vi.mock("@/lib/membership", () => ({
  plansQuery: () => ({
    queryKey: ["test-plans"],
    queryFn: async () => [
      { id: planId, name: "Monthly", months: 1, price: 450, currency: "PKR", active: true },
    ],
  }),
  settingsQuery: () => ({ queryKey: ["test-settings"], queryFn: async () => ({ trialDays: 0 }) }),
  useMemberAccess: () => ({ account: mocks.account, until: null, isFree: false }),
  whatsappLink: () => null,
}));

beforeEach(() => {
  vi.clearAllMocks();
  mocks.checkout.mockResolvedValue({ url: null, error: "Not charged in test" });
  mocks.sync.mockResolvedValue({ activated: 0 });
});
afterEach(cleanup);

describe("GetPay-only membership checkout", () => {
  it("starts GetPay with the selected plan and recovers only GetPay payments", async () => {
    const Page = Route.options.component;
    if (!Page) throw new Error("Plans page missing");
    const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
    render(
      <QueryClientProvider client={client}>
        <Page />
      </QueryClientProvider>,
    );

    fireEvent.click(await screen.findByRole("button", { name: "Pay with GetPay" }));

    await waitFor(() => expect(mocks.checkout).toHaveBeenCalledWith({ data: { planId } }));
    expect(mocks.checkout).toHaveBeenCalledTimes(1);
    expect(mocks.sync).toHaveBeenCalledTimes(1);
    client.clear();
  });
});
