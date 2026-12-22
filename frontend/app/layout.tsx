import "@fontsource/inter/latin-400.css";
import "@fontsource/inter/latin-600.css";
import "@fontsource/inter/latin-700.css";
import "material-symbols/outlined.css";
import "./style.css";
export const metadata = {
  title: "Uber AI Resolve",
  description: "Independent synthetic rider support demonstration",
  robots: { index: false, follow: false },
};
export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en-IN">
      <body>{children}</body>
    </html>
  );
}
