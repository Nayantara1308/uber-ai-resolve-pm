const api = process.env.RESOLVE_API;
export default {
  experimental: { proxyTimeout: 85000 },
  devIndicators: false,
  poweredByHeader: false,
  async rewrites() {
    return api ? [{ source: "/api/:path*", destination: api + "/:path*" }] : [];
  },
};
