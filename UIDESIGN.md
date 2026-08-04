
Below is a **clean, reusable Markdown UI Design Guide** for your SignaLink project. You can paste this into Notion, GitHub README, or keep it beside Figma as your **design reference system**.

---

# 🧠 SignaLink UI Design System (Markdown Guide)

## 📌 Project Identity

**SignaLink** is a modern, accessibility-focused AI application that performs **real-time American Sign Language (ASL) recognition** using **Edge AI (TensorFlow Lite)**.

### Design Goals

* Accessibility-first (easy for all users)
* Offline AI experience (no internet dependency)
* Calm and trustworthy UI
* Minimal, clean, professional interface
* Cross-platform (Mobile → Desktop → Future iOS)

---

# 🎨 Core Design Direction

## 🌿 Visual Style

We use a:

> **Mint Blue-Green “Accessibility AI” Theme**

This represents:

* Trust (AI + accessibility)
* Calmness (learning + communication)
* Modern technology
* Healthcare-like clarity
* Inclusive design

---

# 🎨 Color System (IMPORTANT)

## 🌟 Primary Palette (Mint AI Theme)

| Role         | Color      | Hex         |
| ------------ | ---------- | ----------- |
| Primary      | Mint Teal  | `#4FD1C5` |
| Primary Dark | Deep Teal  | `#2C7A7B` |
| Secondary    | Soft Aqua  | `#81E6D9` |
| Accent Mint  | Fresh Mint | `#A7F3D0` |

---

## 🧱 Background & Surface

| Role            | Color          | Hex         |
| --------------- | -------------- | ----------- |
| Background      | Ice White      | `#F7FCFC` |
| Surface         | White          | `#FFFFFF` |
| Card Background | Soft Mint Tint | `#ECFEFF` |
| Divider         | Light Gray     | `#E5E7EB` |

---

## 📝 Text Colors

| Role           | Color      | Hex         |
| -------------- | ---------- | ----------- |
| Primary Text   | Dark Slate | `#1F2937` |
| Secondary Text | Gray       | `#6B7280` |

---

## 🚦 Status Colors (AI Feedback)

| Status                       | Color | Hex         |
| ---------------------------- | ----- | ----------- |
| Success (Correct Prediction) | Green | `#22C55E` |
| Warning                      | Amber | `#F59E0B` |
| Error                        | Red   | `#EF4444` |

---

## 🌙 Dark Mode (Optional Future)

| Role       | Color     | Hex         |
| ---------- | --------- | ----------- |
| Background | Dark Navy | `#0F172A` |
| Surface    | Dark Card | `#1E293B` |
| Primary    | Mint      | `#5EEAD4` |
| Text       | White     | `#F8FAFC` |

---

# ✨ Typography System

## Font Style

* Modern sans-serif (e.g., Inter / Roboto)
* Clean, readable, no decorative fonts

## Hierarchy

| Level  | Style                       |
| ------ | --------------------------- |
| H1     | Bold, large (App titles)    |
| H2     | Semi-bold (Section headers) |
| Body   | Regular (UI text)           |
| Labels | Medium weight               |

## Accessibility Rule

* Minimum font size: 14–16px
* High contrast always required

---

# 🧩 UI Design Principles

## 1. Accessibility First

* Large buttons
* Clear contrast
* Simple layout
* No clutter

## 2. Material Design 3

* Rounded corners (12–16px)
* Soft shadows
* Clean spacing
* Floating surfaces

## 3. AI-Friendly Interface

* Show confidence clearly
* Use progress indicators
* Avoid confusing elements

---

# 🧱 Component Design System

## 🔘 Buttons

### Primary Button

* Background: `#4FD1C5`
* Text: White
* Radius: 16px

### Secondary Button

* Border: `#4FD1C5`
* Transparent background
* Mint text

---

## 🪟 Cards

* Background: `#FFFFFF` or `#ECFEFF`
* Radius: 16–20px
* Soft shadow
* Padding: generous spacing

---

## 📊 Prediction UI (Core Feature)

* Large letter display (A–Z)
* Confidence bar (0–100%)
* Status chip:

  * Recognizing
  * Ready
  * Paused

---

## 📱 Navigation

### Bottom Nav (Mobile)

* Home
* Recognition
* History
* Settings

Style:

* Minimal
* Icon + label
* Active mint highlight

---

# 📱 Screen Design Structure

## 1. Splash Screen

* Mint gradient background
* App name
* Loading indicator

---

## 2. Home Screen

* Welcome message
* Start Recognition button
* Feature cards:

  * Offline AI
  * TensorFlow Lite
  * Real-time recognition

---

## 3. Recognition Screen (CORE SCREEN)

* Camera preview (70%)
* Prediction card below
* Start / Pause buttons
* Confidence indicator

---

## 4. History Screen

* List of past predictions
* Timestamp + confidence
* Delete option

---

## 5. Settings Screen

* Theme toggle
* Camera settings
* Model info
* Offline indicator

---

## 6. About Screen

* Project info
* Tech stack
* University info

---

# 🖥️ Desktop Adaptation Rule

When converting to Windows:

* Use sidebar navigation instead of bottom nav
* Split layout:

  * Left: Navigation
  * Center: Camera
  * Right: Prediction panel

---

# 🧠 Design Strategy (VERY IMPORTANT)

## Always follow this workflow:

### Step 1: Wireframe (layout only)

→ no colors

### Step 2: UI design (mint theme)

→ apply full design system

### Step 3: Component extraction

→ reuse buttons/cards

### Step 4: Prototype

→ connect screens

### Step 5: Iterate (v1, v2, v3)

→ never delete old versions

---

# 📸 Evidence for Dissertation

Save:

* Design system
* Wireframes
* UI iterations (v1, v2, v3)
* Final screens
* Prototype flow

This proves:

> iterative software engineering design process

---

# 🎯 Final Design Identity Statement

> SignaLink uses a mint blue-green accessibility-focused design system inspired by Material Design 3. The interface emphasizes clarity, trust, and inclusivity, supporting real-time AI-based sign language recognition through a clean and minimal user experience across mobile and desktop platforms.

---

# 🚀 How to Use This

Whenever you design in Figma, check:

✔ Am I using mint palette?
✔ Is spacing clean and readable?
✔ Is it accessibility-friendly?
✔ Is UI simple enough for real users?
✔ Does it support AI feedback clearly?

---

If you want next, I can:
👉 turn this into a **Figma component checklist**
👉 or create a **ready-to-use Flutter theme (ThemeData code)**
👉 or guide your **first mobile frame setup step-by-step in Figma**
