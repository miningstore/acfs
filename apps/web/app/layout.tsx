import type { Metadata } from "next";
import { Bricolage_Grotesque, Fraunces } from "next/font/google";
import "./globals.css";

const bricolage = Bricolage_Grotesque({
  variable: "--font-sans-base",
  subsets: ["latin"],
});

const fraunces = Fraunces({
  variable: "--font-display-base",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: "ACFS Wizard",
  description:
    "Interactive setup wizard for the Agentic Coding Flywheel on Ubuntu.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body className={`${bricolage.variable} ${fraunces.variable} antialiased`}>
        {children}
      </body>
    </html>
  );
}
