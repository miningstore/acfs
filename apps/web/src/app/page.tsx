'use client'

import { useState } from 'react'
import Link from 'next/link'

export default function HomePage() {
  const [currentStep, setCurrentStep] = useState(0)

  const steps = [
    {
      title: 'Welcome to ACFS',
      description: 'Transform your Ubuntu VPS into an AI-powered development environment',
      content: (
        <div className="space-y-6">
          <div className="text-center space-y-4">
            <h1 className="text-4xl font-bold text-primary">
              Agentic Coding Flywheel Setup
            </h1>
            <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
              A comprehensive bootstrapping system that transforms a fresh Ubuntu VPS
              into a fully-configured AI-powered development environment in approximately 30 minutes.
            </p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mt-8">
            <div className="border border-border rounded-lg p-6">
              <h3 className="text-lg font-semibold mb-2">🚀 Quick Start</h3>
              <p className="text-muted-foreground mb-4">
                For experienced developers who want to jump straight into installation.
              </p>
              <Link
                href="/install"
                className="inline-flex items-center px-4 py-2 bg-primary text-primary-foreground rounded-md hover:bg-primary/90 transition-colors"
              >
                Start Installation →
              </Link>
            </div>

            <div className="border border-border rounded-lg p-6">
              <h3 className="text-lg font-semibold mb-2">📖 Guided Setup</h3>
              <p className="text-muted-foreground mb-4">
                Step-by-step wizard with explanations and progressive disclosure.
              </p>
              <button
                onClick={() => setCurrentStep(1)}
                className="inline-flex items-center px-4 py-2 bg-secondary text-secondary-foreground rounded-md hover:bg-secondary/80 transition-colors"
              >
                Start Wizard →
              </button>
            </div>
          </div>
        </div>
      )
    },
    {
      title: 'System Requirements',
      description: 'Ensure your system meets the requirements',
      content: (
        <div className="space-y-6">
          <h2 className="text-2xl font-bold">System Requirements</h2>

          <div className="space-y-4">
            <div className="border border-border rounded-lg p-4">
              <h3 className="font-semibold text-green-600">✅ Operating System</h3>
              <p className="text-muted-foreground">Ubuntu 22.04+ (auto-upgraded to 25.10)</p>
            </div>

            <div className="border border-border rounded-lg p-4">
              <h3 className="font-semibold text-green-600">✅ Installation Modes</h3>
              <div className="mt-2 space-y-2">
                <div>
                  <span className="font-medium">Vibe Mode:</span> Passwordless sudo, optimized for throwaway VPS experimentation
                </div>
                <div>
                  <span className="font-medium">Safe Mode:</span> Standard sudo restrictions for production-like environments
                </div>
              </div>
            </div>

            <div className="border border-border rounded-lg p-4">
              <h3 className="font-semibold text-blue-600">📦 What Gets Installed</h3>
              <div className="mt-2 text-sm text-muted-foreground">
                <p><strong>35+ tools</strong> across 6 categories:</p>
                <ul className="list-disc list-inside mt-1 space-y-1">
                  <li>Modern shell environment (zsh, oh-my-zsh, powerlevel10k)</li>
                  <li>Language runtimes (bun, uv, Rust, Go)</li>
                  <li>Development tools (tmux, ripgrep, neovim)</li>
                  <li>AI coding agents (Claude Code, Codex, Gemini)</li>
                  <li>Cloud platforms (Vault, Wrangler, Supabase)</li>
                  <li>Dicklesworthstone coordination stack (8 specialized tools)</li>
                </ul>
              </div>
            </div>
          </div>

          <div className="flex justify-between">
            <button
              onClick={() => setCurrentStep(0)}
              className="px-4 py-2 border border-border rounded-md hover:bg-muted transition-colors"
            >
              ← Back
            </button>
            <button
              onClick={() => setCurrentStep(2)}
              className="px-4 py-2 bg-primary text-primary-foreground rounded-md hover:bg-primary/90 transition-colors"
            >
              Continue →
            </button>
          </div>
        </div>
      )
    },
    {
      title: 'Installation Method',
      description: 'Choose your preferred installation approach',
      content: (
        <div className="space-y-6">
          <h2 className="text-2xl font-bold">Choose Installation Method</h2>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div className="border border-border rounded-lg p-6 cursor-pointer hover:border-primary transition-colors">
              <h3 className="text-lg font-semibold mb-2 text-green-600">🎯 Vibe Mode</h3>
              <ul className="text-muted-foreground space-y-1 text-sm mb-4">
                <li>• Passwordless sudo access</li>
                <li>• Permissive agent flags</li>
                <li>• Optimized for experimentation</li>
                <li>• Perfect for throwaway VPS</li>
              </ul>
              <Link
                href="/install?mode=vibe"
                className="inline-flex items-center px-4 py-2 bg-green-600 text-white rounded-md hover:bg-green-700 transition-colors w-full justify-center"
              >
                Choose Vibe Mode
              </Link>
            </div>

            <div className="border border-border rounded-lg p-6 cursor-pointer hover:border-primary transition-colors">
              <h3 className="text-lg font-semibold mb-2 text-blue-600">🛡️ Safe Mode</h3>
              <ul className="text-muted-foreground space-y-1 text-sm mb-4">
                <li>• Standard sudo restrictions</li>
                <li>• Confirmation dialogs</li>
                <li>• Production-like security</li>
                <li>• Recommended for servers</li>
              </ul>
              <Link
                href="/install?mode=safe"
                className="inline-flex items-center px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 transition-colors w-full justify-center"
              >
                Choose Safe Mode
              </Link>
            </div>
          </div>

          <div className="flex justify-between">
            <button
              onClick={() => setCurrentStep(1)}
              className="px-4 py-2 border border-border rounded-md hover:bg-muted transition-colors"
            >
              ← Back
            </button>
            <div className="text-sm text-muted-foreground">
              Select a mode above to continue
            </div>
          </div>
        </div>
      )
    }
  ]

  return (
    <main className="container mx-auto px-4 py-8">
      <div className="max-w-4xl mx-auto">
        {/* Progress indicator */}
        {currentStep > 0 && (
          <div className="mb-8">
            <div className="flex items-center space-x-2">
              {steps.map((_, index) => (
                <div key={index} className="flex items-center">
                  <div
                    className={`w-8 h-8 rounded-full flex items-center justify-center text-sm font-medium ${
                      index <= currentStep
                        ? 'bg-primary text-primary-foreground'
                        : 'bg-muted text-muted-foreground'
                    }`}
                  >
                    {index + 1}
                  </div>
                  {index < steps.length - 1 && (
                    <div
                      className={`w-8 h-1 ${
                        index < currentStep
                          ? 'bg-primary'
                          : 'bg-muted'
                      }`}
                    />
                  )}
                </div>
              ))}
            </div>
            <div className="mt-2">
              <h2 className="text-lg font-semibold">{steps[currentStep].title}</h2>
              <p className="text-muted-foreground">{steps[currentStep].description}</p>
            </div>
          </div>
        )}

        {/* Current step content */}
        <div className="bg-card border border-border rounded-lg p-8">
          {steps[currentStep].content}
        </div>
      </div>
    </main>
  )
}