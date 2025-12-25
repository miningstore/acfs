import type { Metadata } from 'next'
import { Inter } from 'next/font/google'
import './globals.css'

const inter = Inter({ subsets: ['latin'] })

export const metadata: Metadata = {
  title: 'ACFS Setup Wizard',
  description: 'Agentic Coding Flywheel Setup - Transform your Ubuntu VPS into an AI-powered development environment',
  keywords: ['Ubuntu', 'VPS', 'AI', 'development', 'setup', 'automation', 'coding'],
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en" suppressHydrationWarning>
      <body className={inter.className} suppressHydrationWarning>
        <div className="min-h-screen bg-background">
          {children}
        </div>
      </body>
    </html>
  )
}