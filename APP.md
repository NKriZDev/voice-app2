# Green Chat (Frontend UI Spec)

This document describes (very specifically) how the **Green Chat** app UI should look and behave on **Android (React Native)**, based on the current implementation in `mobile-rn/`.

Scope:
- Frontend only (no real chat backend, no real voice, no auth).
- The “voice” experience is **UI-only** (a modal overlay + toggles).
- Navigation is a left **drawer** (hamburger menu) + a single main chat screen.

---

## 1) Global Design System

### 1.1 Color tokens

Use these exact colors (hex/rgba), matching `mobile-rn/src/theme/colors.ts`.

**Dark mode (default)**
- `bg`: `#020617` (app background)
- `header`: `rgba(15, 23, 42, 0.9)` (top header background)
- `sidebar`: `#0f172a` (drawer background)
- `card`: `#1e293b` (cards, bubbles, inputs)
- `cardAlt`: `rgba(255, 255, 255, 0.06)` (pressed states, disabled surfaces)
- `border`: `#1f2937` (borders/dividers)
- `text`: `#e2e8f0` (primary text)
- `textMuted`: `#94a3b8` (secondary text/icons)
- `textFaint`: `#64748b` (timestamps, section headers, placeholders)
- `accent`: `#10b981` (emerald; voice indicators, tiny accents)
- `accent2`: `#059669` (emerald darker; primary buttons, outgoing message bubble)
- `danger`: `#ef4444` (hang up button, MicOff/VolumeX state)
- `warning`: `#fbbf24` (sun icon in dark mode)
- `sky`: `#38bdf8` (selected channel highlight)
- `overlay`: `rgba(2, 6, 23, 0.6)` (modal dim background)

**Light mode**
- `bg`: `#f8fafc`
- `header`: `rgba(255, 255, 255, 0.85)`
- `sidebar`: `#ffffff`
- `card`: `#ffffff`
- `cardAlt`: `rgba(15, 23, 42, 0.04)`
- `border`: `#e2e8f0`
- `text`: `#334155`
- `textMuted`: `#64748b`
- `textFaint`: `#94a3b8`
- `accent`: `#10b981`
- `accent2`: `#059669`
- `danger`: `#ef4444`
- `warning`: `#f59e0b`
- `sky`: `#0284c7`
- `overlay`: `rgba(15, 23, 42, 0.35)`

Additional hard-coded colors used in a few places:
- Blue avatar: `#3b82f6`
- Voice connected green dot: `#22c55e`
- Voice connected title green text: `#4ade80`
- Some translucent borders: `rgba(148, 163, 184, 0.18)`, `rgba(255,255,255,0.08)`, `rgba(255,255,255,0.10)`, `rgba(255,255,255,0.06)`, `rgba(255,255,255,0.12)`

### 1.2 Corner radius

Use these exact radii (from `mobile-rn/src/theme/theme.ts`):
- `sm`: 10
- `md`: 14
- `lg`: 18
- `xl`: 22
- `xxl`: 28

### 1.3 Spacing scale

Use these exact spacings:
- `xs`: 6
- `sm`: 10
- `md`: 14
- `lg`: 18
- `xl`: 24

### 1.4 Typography

Use platform system fonts:
- Regular: Android `sans-serif`
- Bold: Android `sans-serif-medium`

Typical sizes used:
- 18 (app title, empty-state title)
- 16 (channel title in header)
- 14 (message text, channel labels)
- 13 (user name in messages and cards, voice header title)
- 12 (drawer section headers, device row label)
- 11 (timestamps and user ID)

### 1.5 Shadow style

Use subtle “card” shadows (especially for avatars and the user card). The theme defines 3 levels:
- `sm`: opacity 0.18, radius 6, offset (0,2), elevation 2
- `md`: opacity 0.22, radius 10, offset (0,4), elevation 4
- `lg`: opacity 0.28, radius 18, offset (0,10), elevation 8

---

## 2) App Structure (Screens + Navigation)

### 2.1 Root navigation

- The app is a single drawer navigator (`mobile-rn/src/navigation/RootNavigator.tsx`).
- Only one screen exists: **Chat**.
- The drawer opens from the left and overlays the content (“front” drawer type).
- Drawer width is **304 px**.
- The navigator header is hidden (`headerShown: false`).

### 2.2 Layout expectation on phone

When the drawer is closed:
- The user sees the **Chat screen** full width.
- A **hamburger icon** at top-left opens the drawer.

When the drawer is open:
- A left panel of width 304 slides over the chat content.

---

## 3) Drawer (Left Sidebar)

### 3.1 Drawer background + safe areas

- Drawer background: `theme.colors.sidebar`.
- Top padding: respects safe area inset (`paddingTop = insets.top`).
- Right edge shows a divider border: `borderRightWidth: 1`, `borderRightColor: theme.colors.border`.

### 3.2 Brand header (top of drawer)

Container style:
- Horizontal padding: `theme.spacing.lg` (18)
- Vertical padding: `theme.spacing.lg` (18)
- Border bottom: 1px with `theme.colors.border`
- Row layout: left aligned app name, right aligned “pulse dot”
- Background color:
  - Dark mode: `#0b2a23` (deep teal/emerald tint)
  - Light mode: `#ecfdf5` (very pale mint)

App name text (“Green Chat”):
- Color: `theme.colors.accent2` (`#059669`)
- Font: bold
- Size: 18
- Letter spacing: 0.2

Pulse dot (right side):
- Size: 12×12
- Shape: fully round (radius 999)
- Background: `theme.colors.accent` (`#10b981`)
- Has a glow-like shadow (shadowColor = accent, strong shadowOpacity, elevation ~8).

### 3.3 Scroll content

Scroll area:
- Padding: `theme.spacing.md` (14)
- Bottom padding: `theme.spacing.xl` (24)
- Vertical gaps between major blocks: `theme.spacing.lg` (18)

#### 3.3.1 Section title text (“Text Channels”, “Voice”)

- Uppercased via style (`textTransform: 'uppercase'`)
- Font: bold
- Size: 12
- Letter spacing: 0.8
- Color: `theme.colors.textFaint`
- Slight horizontal padding: `theme.spacing.xs` (6)

#### 3.3.2 Channel list rows

Each channel row is a pressable that contains:
- A hash icon (lucide `Hash`) on the left
- The channel name text on the right

Row layout:
- Horizontal padding: `theme.spacing.md` (14)
- Vertical padding: 10
- Row gap between icon and text: 10
- Border radius: `theme.radius.xl` (22)
- Default background: transparent

Unselected state:
- Hash icon color: `theme.colors.textMuted`
- Channel label color: `theme.colors.textMuted`
- Channel label font size: 14
- Channel label font: regular
- Label truncates to 1 line

Selected channel state:
- Background color:
  - Dark: `rgba(12, 74, 110, 0.28)` (bluish highlight)
  - Light: `rgba(224, 242, 254, 1)` (light blue highlight)
- Hash icon color: `theme.colors.sky`
- Channel label color: `theme.colors.sky`

Pressed interaction:
- When pressed, the whole row reduces opacity to ~0.85 (visual feedback).

#### 3.3.3 Voice row (“Join voice” / “In voice”)

This is a single row under the “Voice” section.

Base row style:
- Border radius: `theme.radius.xl` (22)
- Border: 1px in `theme.colors.border`
- Horizontal padding: `theme.spacing.md` (14)
- Vertical padding: 12
- Layout: left group + right group (space-between)

Left group:
- Volume icon (lucide `Volume2`) size 18
- Text label:
  - When not in voice: “Join voice”
  - When in voice: “In voice”
- Gap between icon and label: 10
- Default label color: `theme.colors.textMuted`

Active state (when “in voice”):
- Left icon color: `theme.colors.accent`
- Label color: `theme.colors.accent`
- Row border color becomes: `rgba(16, 185, 129, 0.35)`
- Row background becomes: `rgba(16, 185, 129, 0.08)`
- Right side shows the animated **VolumeBars** indicator.

VolumeBars indicator:
- 5 vertical bars, aligned to bottom
- Each bar width: 3
- Bar radius: 999 (pill)
- Bar color: `theme.colors.accent`
- Container height: 12, bar heights fluctuate from ~2px to ~12px (randomized).

Pressed interaction:
- When pressed, row opacity reduces to ~0.85.

### 3.4 Drawer footer: user card + quick actions

Footer container:
- Border top: 1px `theme.colors.border`
- Background: `theme.colors.bg`
- Padding: `theme.spacing.md` (14)
- Bottom padding: `max(insets.bottom, theme.spacing.sm)` (at least 10)

User card container:
- Padding: 10
- Border radius: `theme.radius.xl` (22)
- Border: 1px `theme.colors.border`
- Background: `theme.colors.card`
- Shadow: small (`theme.shadow.sm`)
- Layout: row, space-between

Left side:
- Avatar (see Avatar spec below)
- Next to avatar, a text block (flex 1, minWidth 0):
  - Line 1: current user name (bold, 13, `theme.colors.text`, 1 line)
  - Line 2: “ID: XXXXXX” where XXXXXX is the first 6 chars of the user id (regular, 11, `theme.colors.textFaint`, 1 line)

Right side: 3 square icon buttons (IconButton spec below), in a row with 6px gaps:
1) Theme toggle:
   - If currently dark mode: show **Sun** icon size 18, color `theme.colors.warning`
   - If currently light mode: show **Moon** icon size 18, color `theme.colors.textMuted`
2) Mute toggle:
   - If muted: show **MicOff** icon size 18, color `theme.colors.danger`
   - If not muted: show **Mic** icon size 18, color `theme.colors.textMuted`
3) Deafen toggle:
   - If deafened: show **VolumeX** icon size 18, color `theme.colors.danger`
   - If not deafened: show **Headphones** icon size 18, color `theme.colors.textMuted`

---

## 4) Chat Screen (Main Content)

### 4.1 Screen background

- Full-screen view background: `theme.colors.bg`.

### 4.2 Top header bar

Header container:
- Fixed height: 56
- Background: `theme.colors.header`
- Border bottom: 1px `theme.colors.border`
- Horizontal padding: `theme.spacing.md` (14)
- Layout: `row`, `space-between`, `alignItems: center`

Left header button:
- A pressable square region: 40×40 with radius 12
- Contains hamburger **Menu** icon:
  - Size: 22
  - Color: `theme.colors.textMuted`
- Press action: opens/closes drawer (`toggleDrawer()`).

Center title:
- A row aligned center with gap 8:
  - Hash icon (lucide `Hash`) size 18, color `theme.colors.textMuted`
  - Channel name text:
    - Font: bold
    - Size: 16
    - Color: `theme.colors.text`
    - Max width: 220
    - Truncated to 1 line

Right header placeholder:
- A blank 40×40 view to visually balance the left button (no icon).

### 4.3 Messages list

If the current channel has messages:
- A vertically scrolling list (FlatList).
- List container style:
  - Padding: `theme.spacing.md` (14)
  - Vertical gap between rows: 18
  - Bottom padding: `theme.spacing.xl` (24)
- No visible vertical scroll indicator.

If the current channel has **no messages**:
- Centered empty state:
  - Whole state has slight opacity (0.9) and generous padding (`theme.spacing.xl`).
  - A circular icon container:
    - 86×86
    - Radius 43
    - Background: `rgba(16, 185, 129, 0.12)`
    - Contains Hash icon size 36, color `theme.colors.accent`
  - Title text: “No messages in #CHANNEL”
    - Bold, size 18, color `theme.colors.text`, centered
  - Subtitle: “Send the first one.”
    - Regular, size 13, color `theme.colors.textMuted`, marginTop 8

### 4.4 Message row appearance

Each row is a horizontal chat message “group” consisting of:
- A circular avatar
- A right-side column with meta (name + time) and the bubble

Row container:
- Default direction: left-to-right (incoming messages)
- `alignItems: flex-end` so bubbles sit on the baseline
- Gap between avatar and bubble: 10

For “my message” (outgoing):
- The row is mirrored (`flexDirection: row-reverse`).
- Name/time row is also mirrored (time appears left of the name visually).

Meta row (above bubble):
- Small row above the bubble:
  - Gap: 8
  - Margin bottom: 4
  - Align baseline
- Name:
  - Bold, size 13, color `theme.colors.text`
- Time:
  - Regular, size 11, color `theme.colors.textFaint`

Bubble sizing:
- Bubble container max width is ~78% of available width (`maxWidth: '78%'` on the bubble column).

Incoming bubble:
- Background: `theme.colors.card`
- Border: 1px `theme.colors.border`
- Padding: horizontal 14, vertical 10
- Radius: 18, with a “tail corner” by reducing **bottom-right radius** to 8.
- Text:
  - Color: `theme.colors.text`
  - Size: 14
  - Line height: 20
  - Font: regular

Outgoing bubble:
- Background: `theme.colors.accent2` (`#059669`)
- Border: 1px `rgba(255,255,255,0.12)` (subtle bright border)
- Padding: horizontal 14, vertical 10
- Radius: 18, with a “tail corner” by reducing **bottom-left radius** to 8.
- Text:
  - Color: `#fff`
  - Size: 14
  - Line height: 20
  - Font: regular

### 4.5 Composer (message input bar)

The composer is anchored at the bottom, above the voice overlay (if any).

Composer outer wrap:
- Top border: 1px `theme.colors.border`
- Background: `theme.colors.sidebar` (note: matches drawer background tone)
- Padding: `theme.spacing.md` (14)

Composer inner container:
- Background: `theme.colors.card`
- Border: 1px `theme.colors.border`
- Radius: 22
- Padding: horizontal 8, vertical 8
- Layout: row, align center

Left “emoji” button:
- Pressable round region: 40×40
- Fully circular (radius 999)
- Contains Smile icon size 20, color `theme.colors.textMuted`
- Pressing it simply focuses the input (no emoji UI yet).

Text input:
- Placeholder: `Message #CHANNEL`
- Placeholder color: `theme.colors.textFaint`
- Text color: `theme.colors.text`
- Font: regular
- Size: 14
- Padding: horizontal 10, vertical 10
- Return key type: “send”
- Submitting sends the message and clears input.

Send button (right):
- Pressable square: 42×42
- Radius: 14
- Disabled unless input trimmed is non-empty.
- Enabled background: `theme.colors.accent2`
- Disabled background: `theme.colors.cardAlt`
- Pressed feedback: opacity ~0.92.
- Icon: Send (size 18)
  - Enabled icon color: `#fff`
  - Disabled icon color: `theme.colors.textFaint`

---

## 5) Voice Panel Overlay (UI-only)

This overlay appears when the “Join voice” row in the drawer is activated (isInVoice = true).

### 5.1 Modal + dim overlay

- Uses a full-screen modal with fade animation.
- Background dim is `theme.colors.overlay`:
  - Dark: `rgba(2, 6, 23, 0.6)`
  - Light: `rgba(15, 23, 42, 0.35)`
- Content is vertically and horizontally centered.
- Overlay has padding: `theme.spacing.lg` (18).
- Tapping outside the panel closes it.

### 5.2 Panel card container

Panel wrapper:
- Centered, width 100%
- Panel max width: 340

Panel surface:
- Radius: `theme.radius.xxl` (28)
- Border: 1px `rgba(148, 163, 184, 0.18)`
- Padding: `theme.spacing.md` (14)
- Shadow: large (`theme.shadow.lg`)
- Background (semi-translucent):
  - Dark: `rgba(15, 23, 42, 0.92)`
  - Light: `rgba(255,255,255,0.92)`

### 5.3 Panel header

Header row:
- Row, space-between, align center
- Bottom divider: 1px `rgba(255,255,255,0.08)`
- Padding bottom: 10
- Margin bottom: 12

Left header content:
- A small green status dot: 10×10, fully round, background `#22c55e`
- Title: “Voice Connected”
  - Color: `#4ade80`
  - Bold, size 13
- Gap between dot and title: 8

Right header content:
- A small glyph that visually implies “drag handle”.
- Rendered as the literal text `ƒ<_` (this is what’s in the source).
- Color: `theme.colors.textMuted`
- Font size: 20
- Slight upward offset (marginTop -6)

### 5.4 “Device selector” row

Immediately below the header:
- Pressable row, but currently does nothing.
- Background: `rgba(0,0,0,0.2)`
- Radius: `theme.radius.md` (14)
- Horizontal padding: 12
- Vertical padding: 10
- Margin bottom: 12

Left: label text “Default microphone”
- Color: `theme.colors.textMuted`
- Font: regular
- Size: 12
- 1 line truncated

Right: ChevronDown icon size 16, color `theme.colors.textMuted`

### 5.5 Voice users list

- Scrollable list, max height 220
- Row spacing: 10

Each user row:
- Background: `rgba(255,255,255,0.06)`
- Radius: `theme.radius.md` (14)
- Padding: 10
- Layout: row, space-between, align center

Left side:
- Avatar size 34:
  - Current user: seed “emerald” (background `theme.colors.accent`)
  - Other users: seed “blue” (background `#3b82f6`)
- Name text:
  - Bold size 13
  - Color: `#fff`
  - Single line truncation

Right side (only for current user row):
- If muted, show MicOff icon size 18, color `theme.colors.danger`

### 5.6 Panel actions (bottom)

Two buttons in one row (gap 10), marginTop 12:

Left button (mute toggle):
- Flex: 1
- Background: `rgba(255,255,255,0.10)`
- Radius: `theme.radius.xl` (22)
- Padding vertical: 12
- Centered text
- Pressed opacity ~0.85
- Text:
  - Bold size 13
  - Default color `#fff`
  - If currently muted, the text becomes `theme.colors.danger`
  - Label text:
    - If muted: “Unmute”
    - If unmuted: “Mute”

Right button (“Leave” / hang up):
- Flex: 1
- Background: `theme.colors.danger` (`#ef4444`)
- Radius: `theme.radius.xl` (22)
- Padding vertical: 8
- Pressed opacity ~0.9
- Layout: row centered with gap 8:
  - PhoneOff icon size 18, color `#fff`
  - Text “Leave” bold size 13, color `#fff`

---

## 6) Reusable Components

### 6.1 Avatar

Circular avatar with a single character label (initial).

Sizes:
- Common sizes: 36 (drawer user card), 32 (message list), 34 (voice users list).

Shape:
- Always perfectly circular (radius 999)
- Has small shadow (`theme.shadow.sm`)

Text:
- White `#fff`
- Bold
- Font size = `max(12, floor(size * 0.33))` (so 32 -> 12)

Seed color mapping:
- `gradient`: actually rendered as a solid `theme.colors.sky` background (no gradient)
- `emerald`: background `theme.colors.accent`
- `sky`: background `theme.colors.sky`
- `blue`: background `#3b82f6`
- `slate`: background `theme.colors.card`
- fallback: background `theme.colors.cardAlt`

### 6.2 IconButton

Small square pressable used in the drawer user card.

Container:
- 34×34
- Radius: 10
- Default background transparent
- Pressed background becomes `theme.colors.cardAlt`
- Icon is centered

---

## 7) Default Demo Data (for look & feel)

Channels (in drawer):
- `general`
- `random`
- `support`
- `voice-lounge`

Chat has a few example messages across channels (timestamps like `12:03`, etc.), and sending a message appends a new outgoing message to the current channel with the current time.

---

## 8) Interaction Summary (what should happen when tapped)

Drawer:
- Hamburger icon opens/closes drawer.
- Tapping a channel:
  - Sets it as current channel
  - Main header title updates to that channel name
  - Message list filters to only messages in that channel
- Tapping “Join voice” toggles isInVoice:
  - When enabled: voice row becomes highlighted and VolumeBars animates
  - The Voice Panel modal appears over the chat screen

User card actions:
- Theme button toggles dark/light mode (all colors swap accordingly).
- Mute button toggles muted state (affects icon colors and voice panel current user row).
- Deafen button toggles deafened state (currently only changes icon state; no audio behavior).

Chat composer:
- Typing enables the send button.
- Pressing send or submitting via keyboard:
  - Appends an outgoing message bubble in the current channel
  - Clears the input

Voice panel:
- Tapping outside panel closes it.
- Mute toggles “Mute/Unmute” label and shows MicOff icon on current user row when muted.
- Leave closes the panel (sets isInVoice false).

