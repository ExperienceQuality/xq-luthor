import { type Client, type ClientMeta, type Options as Options2, type RequestResult, type TDataShape } from './client';
import type { GetPortfolioSummaryErrors, GetPortfolioSummaryResponses, LivenessResponses, ReadinessResponses } from './types.gen';
export type Options<TData extends TDataShape = TDataShape, ThrowOnError extends boolean = boolean, TResponse = unknown> = Options2<TData, ThrowOnError, TResponse> & {
    /**
     * You can provide a client instance returned by `createClient()` instead of
     * individual options. This might be also useful if you want to implement a
     * custom client.
     */
    client?: Client;
    /**
     * You can pass arbitrary values through the `meta` object. This can be
     * used to access values that aren't defined as part of the SDK function.
     */
    meta?: keyof ClientMeta extends never ? Record<string, unknown> : ClientMeta;
};
export declare const liveness: <ThrowOnError extends boolean = false>(options?: Options<never, ThrowOnError>) => RequestResult<LivenessResponses, unknown, ThrowOnError>;
export declare const readiness: <ThrowOnError extends boolean = false>(options?: Options<never, ThrowOnError>) => RequestResult<ReadinessResponses, unknown, ThrowOnError>;
export declare const getPortfolioSummary: <ThrowOnError extends boolean = false>(parameters?: {
    currency?: string;
}, options?: Options<never, ThrowOnError>) => RequestResult<GetPortfolioSummaryResponses, GetPortfolioSummaryErrors, ThrowOnError>;
//# sourceMappingURL=sdk.gen.d.ts.map