---
name: ServicePilot
description: Book a trusted home repair in Phnom Penh as easily as ordering in Grab.
colors:
  pipe-blue: "#1463D8"
  pipe-blue-deep: "#0B2E6B"
  pipe-blue-soft: "#E6EEFB"
  on-pipe-blue-soft: "#0B3A8A"
  tape-yellow: "#FFC42E"
  tape-yellow-soft: "#FFF4D1"
  on-tape-yellow: "#3A2A00"
  tape-yellow-deep: "#6B4E00"
  page: "#F4F6FA"
  surface: "#FFFFFF"
  fill: "#EEF1F6"
  hairline: "#E1E6EE"
  field-border: "#8793A8"
  ink: "#0E1726"
  ink-body: "#2A3547"
  ink-secondary: "#55627A"
  ink-muted: "#8E99AD"
  browse-background: "#F4F7FB"
  browse-fill: "#E8EFF8"
  browse-ink: "#172840"
  browse-secondary: "#51637C"
  browse-border: "#D9E2EE"
  browse-control-border: "#71839D"
  danger: "#C7352B"
  danger-soft: "#FCEAE8"
  danger-deep: "#9B271F"
  success: "#18794E"
  success-soft: "#E3F5EC"
  success-deep: "#125C3B"
typography:
  display:
    fontFamily: "Figtree, Kantumruy Pro, sans-serif"
    fontSize: "30px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "-0.015em"
  headline:
    fontFamily: "Figtree, Kantumruy Pro, sans-serif"
    fontSize: "20px"
    fontWeight: 700
    lineHeight: 1.2
  title:
    fontFamily: "Figtree, Kantumruy Pro, sans-serif"
    fontSize: "16.5px"
    fontWeight: 600
    lineHeight: 1.4
  body:
    fontFamily: "Figtree, Kantumruy Pro, sans-serif"
    fontSize: "15.5px"
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: "Figtree, Kantumruy Pro, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.3
rounded:
  chip: "8px"
  control: "12px"
  card: "16px"
  sheet: "24px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
  xxl: "32px"
  gutter: "20px"
components:
  button-primary:
    backgroundColor: "{colors.pipe-blue}"
    textColor: "{colors.surface}"
    rounded: "{rounded.control}"
    height: "52px"
  button-primary-disabled:
    backgroundColor: "{colors.fill}"
    textColor: "{colors.ink-muted}"
  button-secondary:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    height: "52px"
  input:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    padding: "15px 14px"
  input-readonly:
    backgroundColor: "{colors.fill}"
    textColor: "{colors.ink-secondary}"
  choice-row:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    rounded: "{rounded.card}"
    padding: "16px"
  choice-row-selected:
    backgroundColor: "{colors.pipe-blue-soft}"
    textColor: "{colors.ink}"
  notice-waiting:
    backgroundColor: "{colors.tape-yellow-soft}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    padding: "14px"
---

# Design System: ServicePilot

Use this guide when adding or changing a screen. The implemented tokens are in [AppTheme](lib/core/theme/app_theme.dart), and reusable controls are in [shared widgets](lib/shared/widgets/).
Token names map to `AppTheme` constants: `pipe-blue` = `primary`, `tape-yellow` = `accent`, `page` = `background`, `fill` = `surfaceElevated`, `hairline` = `border`, `ink-*` = `text*`.
Research, flows and the sprint plan are in [`docs/UX-PLAN.md`](docs/UX-PLAN.md).

The guide covers the Blue Pipe foundation and the [customer discovery preview](#customer-discovery-preview). Match the reference screen for the flow you are changing.

## Overview

**Creative North Star: "Blue Pipe"**

The blue PVC water pipe that runs along every Phnom Penh wall is the most familiar object in home repair here. ServicePilot borrows its colour and its joints. Pipe Blue is the brand and every primary action; a run of pipe with collar joints is the one recurring motif, as the logo and as the step indicator, and later as the booking status line.

Flow and layout start from the Grab app, because that is the ordering pattern the city already knows: white screens, one brand colour used for actions, one decision per screen, the primary action pinned at the bottom. Everything visual is ours. Material 3 governs components, navigation and motion; the brand is themed through it.

The app is a working tool, used in daylight on mid-range Android phones by someone whose tap is leaking now. It is light, flat and plain. Colour appears only where it does a job.

**Key Characteristics:**
- White form pages, cool neutrals in the shared theme, and blue-gray backgrounds in customer discovery.
- One filled blue button per screen, pinned to the bottom in flows.
- Tape Yellow means "waiting" and nothing else.
- Flat forms: labels above fields, no boxes around groups, a visible field edge.
- One clean type family, with Khmer handled by an automatic fallback.

## Colors

Pipe Blue carries actions across the app. Customer discovery uses its own cool blue-gray palette alongside the shared cool neutrals.

### Primary
- **Pipe Blue** (`pipe-blue`): primary buttons, links, focus borders, selected radios and checkboxes, reached joints, the splash background. White on it measures 5.5:1.
- **Pipe Blue Deep** (`pipe-blue-deep`): tint for the float shadow; reserved for dark brand bands later.
- **Pipe Blue Soft** (`pipe-blue-soft`): selected choice rows and brand notices. Text and icons on it use `on-pipe-blue-soft` (9.1:1).

### Secondary
- **Tape Yellow** (`tape-yellow`): the dot in the current joint and in the logo. A fill or a mark only; never text (1.6:1 on white).
- **Tape Yellow Soft** (`tape-yellow-soft`): background of "waiting" notices.
- **Tape Yellow Deep** (`tape-yellow-deep`): icons and text on Tape Yellow Soft (7.0:1).
- **On Tape Yellow** (`on-tape-yellow`): text on a solid yellow fill (8.7:1).

### Neutral
- **Surface** (`surface`): form pages, cards, sheets, inputs.
- **Page** (`page`): default page background. Customer discovery supplies its own background token.
- **Fill** (`fill`): read-only fields, neutral tags, disabled buttons.
- **Hairline** (`hairline`): 1px dividers and the top edge of the pinned action bar. Decorative; too faint to mark a control.
- **Field Border** (`field-border`): the edge of inputs, outlined buttons and unselected radios (3.1:1 on white).
- **Ink** (`ink`): headings, labels, entered text (18:1).
- **Ink Body** (`ink-body`): paragraphs.
- **Ink Secondary** (`ink-secondary`): subtitles, helper text, placeholders, flow titles (6.2:1).
- **Ink Muted** (`ink-muted`): disabled text only (2.9:1). Never carries information.

### Status
- **Danger / Soft / Deep**: field errors use Danger (5.3:1 on white); error snackbars and text on Danger Soft use Danger Deep (6.7:1).
- **Success / Soft / Deep**: confirmations; text and icons on Success Soft use Success Deep (7.1:1).

### Named Rules
**The Waiting Rule.** Tape Yellow appears only when something is pending: an account awaiting verification, the current step, later a booking awaiting the provider. If nothing is waiting, the only yellow on screen is the logo's joint.

**The One Fill Rule.** One filled Pipe Blue button per screen. Alternatives are outlined or text.

**The Not Colour Alone Rule.** Every status pairs its colour with an icon and words. The password strength meter states its level in text under the bar.

## Typography

**Font:** Figtree for all Latin text.
**Khmer fallback:** Kantumruy Pro, applied automatically to any Khmer characters.

**Character:** one friendly, rounded, clean family. Headings differ from body by weight and size only. Figtree is narrower than most UI sans faces, so provider names, areas and prices fit on one line more often on a 360dp phone. Its round geometric shapes match Kantumruy Pro, so mixed Khmer and English lines read as one voice. Chosen by the team on 13 Nov 2026 from a six-font comparison (Figtree, Onest, Manrope, Bricolage Grotesque, Gabarito, Inter).

### Hierarchy
- **Display** (700, 30px, 1.2, tracking -0.015em): the one heading on each screen (`SpPageHeader`); 40px for the name on the splash.
- **Headline** (700, 20px): section headings inside a form (`SpFormSection`); 28px in result and dead-end states (`SpStatusHero`).
- **Title** (600, 16.5px): choice-row titles; button labels at 16px.
- **Body** (400, 15.5px, 1.5): subtitles and messages; 14px in notices and choice-row descriptions.
- **Label** (600, 14px): field labels; 15px in the top bar for the flow title, in Ink Secondary.
- **Caption** (400 to 600, 13px): helper text, step count, footnotes.

### Named Rules
**The Role Rule.** Use `AppTheme.display()`, `AppTheme.text()`, or the theme's text roles. Match the relevant screen pattern. The sizes above describe the account screens, and discovery uses the hierarchy below.

**The Khmer Room Rule.** No layout depends on an English string length: titles wrap, buttons ellipsise, nothing sits in a fixed-height box. Khmer needs more height than Latin, so leave line height at 1.5 or more wherever text can wrap.

**The Weight Floor Rule.** Nothing lighter than 400 below 18px.

**The No Literals Rule.** Every string a person can read comes from `context.l10n` (`lib/l10n/app_en.arb`). Sentences with a variable use a placeholder, never string concatenation, because word order changes in Khmer.

## Layout

A single column on a 4dp grid with steps of 4, 8, 12, 16, 24 and 32.

- **Gutter:** 20dp on form and flow pages. Content is capped at 480dp and centred on wider screens.
- **Flow page** (`SpFlowPage`): a 48dp top bar with the back arrow, a small flow title and the joint steps; scrolling content; the primary action pinned at the bottom on a Surface strip with a Hairline top edge, above the keyboard and inside the safe area.
- **Role home** (`SpTabScaffold`): one page per tab above a bottom navigation bar. See [Role homes](#role-homes-and-bottom-navigation).
- **Entry page** (log in): no back arrow; wordmark, heading, form, then alternatives in descending importance.
- **Rhythm:** 6dp from a label to its field, 16dp between fields, 32dp between sections, 24dp from the page header to the first block. Space between groups is at least twice the space within one.
- **Touch:** every target is at least 48dp, including the back arrow, the password eye, text links and the remember-me row.
- **Back:** the system Back gesture always works; when there is nothing to pop, Back goes to the screen the flow came from.

## Elevation & Depth

Flat. Depth comes from the page tone against white and from 1px edges. Nothing that scrolls with the page has a shadow.

### Shadow Vocabulary
- **Float** (`0 6px 20px` Pipe Blue Deep at 10%; `AppTheme.floatShadow`): reserved for elements that stay put while content scrolls under them (the cart bar in a later sprint). Not used in Sprint 1.

### Named Rules
**The Flat Rule.** No gradients, glows, glass or blur. A coloured area is one flat fill.

## Shapes

Medium rounding that grows with the object: tags 8dp, buttons and inputs 12dp, cards and choice rows 16dp, sheets 24dp on the top corners. Radios, joints and avatars are round. Edges are 1px; selection and focus thicken to 2px in Pipe Blue. Icons are Material Symbols, rounded or outlined, 20dp inside fields and 24dp elsewhere; no emoji, no second icon set. The Google "G" is the only mark that carries its own colour.

## Components

Plain and dependable: large targets, labels that say what happens, obvious state.

### Buttons
- **Primary** (`SpPrimaryButton`): Pipe Blue fill, white 16px label, 52dp tall, 12dp corners, full width. While loading it shows a white spinner and keeps its size and colour. Disabled is Fill with Ink Muted text.
- **Secondary** (`SpSecondaryButton`): Surface with a Field Border edge and Ink label; optional leading icon. Destructive actions use the same shape with Danger Deep text.
- **Google** (`SpGoogleButton`): secondary button with the blue "G".
- **Text** (`SpTextButton`): Pipe Blue 15px label with a 48dp target, for "Forgot password?" and footer links.
- **Back** (`SpBackButton`): a bare 24dp arrow in a 48dp target with a "Back" tooltip.

### Inputs / Fields
- **Style** (`SpTextField`, `SpPasswordField`): label above; white field with a Field Border edge, 12dp corners; a 20dp leading icon that names the field type; placeholder in Ink Secondary showing an example value.
- **Focus:** the edge becomes 2px Pipe Blue and the leading icon turns blue.
- **Error:** the edge turns Danger and a 13px message under the field says what to fix, up to three lines.
- **Read-only:** Fill background with Ink Secondary text (the invited email on activation).
- **Password:** a show/hide eye with its own 48dp target and tooltip; paste is never blocked.

### Choice row
`SpChoiceRow`: a full-width row with an icon, a title, one line of description and a radio at the trailing edge. Selected: Pipe Blue Soft fill, 2px Pipe Blue edge, blue icon and filled radio. The pinned button names the selection ("Continue as homeowner").

### Joint steps (signature)
`SpJointSteps`: a run of pipe with a round collar joint per step. Reached joints and the pipe between them are Pipe Blue; the current joint carries a Tape Yellow dot; joints ahead are white with a Field Border ring. Joints are 14dp joined by 18dp of pipe so three steps fit beside a flow title. A count ("2 of 3") follows in words, and the whole run is announced as "Step 2 of 3".

### Sign-up flow
`RegistrationFlow` (`lib/features/auth/widgets/registration_flow.dart`) holds every sign-up: the role choice is step 1, details step 2, password step 3. The details page carries only the person's or company's details and a pinned "Continue". The password page names the email being registered, shows any verification notice, and lists its rules as a live checklist: a hollow ring that becomes a green tick (`check_circle`) with the label darkening from Ink Secondary to Ink. Back, on screen or from the system, returns from the password page to the details with every value kept.

### Notices and results
- **Notice** (`SpNotice`): a tinted block with a 20dp icon and 14px Ink text, in five tones (`SpTone`). The waiting tone is the only yellow surface in the app.
- **Status hero** (`SpStatusHero`): a 56dp tinted icon tile, a heading and a message, left-aligned. Used for sent, invalid-link and success states.
- **Result sheet** (`showSpResultSheet`): a bottom sheet holding a status hero and one primary button; it closes only through that button.
- **Error snackbar** (`showSpError`): floating, Danger Deep, icon plus message.

### Section and header
- **Page header** (`SpPageHeader`): the screen's one Display heading with an optional subtitle.
- **Form section** (`SpFormSection`): a Headline over a flat group of fields. No box.
- **Or divider** (`SpOrDivider`) and **footer link** (`SpFooterLink`): for alternatives below the primary path.

### Brand
`SpLogoMark`: a rounded Pipe Blue tile with a house drawn as one white run of pipe and a Tape Yellow joint at the ridge; inverted (white tile, blue pipe) on the splash. `SpWordmark` sets it beside the name.

### Motion
State changes only, 150 to 250ms: the joint filling, a field focusing, the splash fading in (350ms, once). No entrance choreography, no looping motion.

## Role homes and bottom navigation

Every signed-in role lands on a home with a bottom navigation bar ([`SpTabScaffold`](lib/shared/widgets/sp_tabs.dart)). Each tab holds one job, so nothing is reached by scrolling past another list. Screens opened from a tab (a booking, a provider, a form) push over the whole home and keep their own back arrow; the bar shows on the home only.

| Role | Tabs |
| --- | --- |
| [Homeowner](lib/shared/home/customer_home.dart) | **Home** (greeting, Browse services, categories), **Bookings** (bookings, then outlined **Booking history**), **Quotes**, **Account** |
| [Independent technician](lib/shared/home/technician_home.dart) and [company](lib/shared/home/company_home.dart) ([`ProviderHomeTabs`](lib/shared/home/provider_home_tabs.dart)) | **Jobs** (greeting, **Incoming requests**, current jobs, completed records), **Quotes**, **Services** (listings and **Add**), **Account** |
| [Company technician](lib/shared/home/company_technician_home.dart) | **Jobs**, **Account** |
| [Platform Admin](lib/shared/home/admin_home.dart) | **Overview** (counts and applications), **Tools** (support lookups, service catalog), **Account** |

- **Bar:** the themed Material 3 `NavigationBar` on Surface with a Hairline top edge, 68dp tall. Two to four destinations, each an outlined icon that fills when selected, with its label always shown. The selected item has a Pipe Blue Soft pill, an `on-pipe-blue-soft` icon and a Pipe Blue label; the rest are Ink Secondary. Labels are one short noun from `nav*` in the localization files.
- **Tab page** (`SpTabPage`): a scrolling single column inside the top safe area with 16dp gutters (20dp on homeowner tabs) and the 480dp width cap. The first tab opens with the greeting ([`HomeGreetingHeader`](lib/shared/home/home_widgets.dart), or the discovery header for homeowners); every other tab opens with one 20px heading (`SpTabHeading` or the list's own heading).
- **Account** ([`AccountTab`](lib/shared/home/home_widgets.dart)): a round Pipe Blue Soft initials mark beside the name and role, then up to three white cards of rows split by inset Hairlines. The first holds email, phone and company as an icon with a label over the value. The second holds that role's actions (**Edit profile**, **Invite Technician**) as 56dp rows with an icon, a label and a chevron (`AccountAction`). The last holds **Log out** alone in Danger Deep with no chevron. Log out lives here and nowhere else.
- **Behaviour:** a tab is built the first time it is opened and keeps its scroll position and loaded lists afterwards. System Back on any other tab returns to the first tab; on the first tab it leaves the app.
- **Permissions:** leave out a tab the account cannot use instead of showing it empty. A provider without the booking inbox has no Jobs or Quotes and starts on Services; an inactive admin has no Tools.
- Keep role tools on the tab they belong to. Add a destination only for a new top-level job, and never go past five.

## Customer discovery preview

Use the cool blue-gray palette on Customer Home, Categories, the provider list, and the provider profile. Apply the `browse*` tokens at the screen or component level. Keep Pipe Blue for actions, focus, and the brand mark. Use Tape Yellow for pending states and the existing brand and step marks. Soft corners and a clear browsing hierarchy draw on the [Home Service Booking App reference](https://dribbble.com/shots/26804635-Home-Service-Booking-App).

| Token in `AppTheme` | Use |
| --- | --- |
| `browseBackground` | Cool blue-gray page background |
| `surface` | White cards, search field, and pinned action bar |
| `browseFill` | Pale blue category icon tiles and provider type badges |
| `browseInk` | Navy headings, badge text, and recorded rating stars |
| `browseSecondary` | Supporting text such as examples, service areas, and review counts |
| `browseBorder` | Decorative card edges, dividers, and the action bar separator |
| `browseControlBorder` | Visible boundaries for search fields and outlined browse actions |

Use a single column with `SpContentWidth`, 16dp gutters on category and provider screens, and flat white cards with `AppTheme.radiusCard`. Use the existing compact screen and card titles and give the provider name the largest type on the profile. Reuse the shared buttons and notices. Use `browseControlBorder` for search and outlined browse actions. Search and the Home browse action have a 2dp Pipe Blue focus outline. Category and provider cards use a light Pipe Blue tint when focused.

On white, `browseInk` measures 14.85:1, `browseSecondary` 6.13:1, and `browseControlBorder` 3.86:1. Supporting text measures 5.71:1 and the control outline 3.60:1 against the blue-gray page. The decorative card edge separates surfaces.

| Screen | Reference pattern |
| --- | --- |
| [Customer Home](lib/shared/home/customer_home.dart) | The **Home** tab. Put Service categories directly below the greeting. Group Browse services and the [category tiles](#category-tiles) under that heading. Bookings and quotes sit on their own tabs. |
| [Categories](lib/features/services/screens/categories_screen.dart) | Place search above a single list. Reuse [`CategoryCard`](lib/features/services/widgets/category_card.dart) for a full-width tap target with a wrapping title and service examples. |
| [Provider list](lib/features/providers/screens/provider_list_screen.dart) | Make each provider card one tap target. Lead with the name and type, then show the rating summary, coverage, and an unavailable state when applicable. |
| [Provider profile](lib/features/providers/screens/provider_detail_screen.dart) | Group provider identity, rating, availability, and service areas in the top card. Follow with specialties and About when supplied. Pin one blue action on a white bar above the bottom safe area. |

### Category tiles

The Home tab shows categories as a bento grid ([`CategoryTileGrid`](lib/features/services/widgets/category_tile.dart)), a layout borrowed from Orkun's home and drawn in our own tints and icons. The Categories screen keeps the `CategoryCard` list, because search results read better as rows.

- **Grid:** the first category spans the full width; the rest sit two to a row with a 12dp gap, equal height within a row. A last odd category spans the row. Two columns, never three, so Khmer names fit at 320dp and 130% text.
- **Tile** (`CategoryTile`): a flat tinted card with 16dp corners and a 1px edge in the arc colour. The name sits top-left in `browseInk` (700, 15px; 17px on a wide tile) and can wrap; the tile grows with it from a 124dp minimum (128dp wide). The category's Material icon (36dp, 56dp wide) sits bottom-right on a large darker flat arc, a circle clipped by the corner. A wide tile also shows up to three popular services in `browseSecondary`, kept clear of the arc.
- **Tints** (`AppTheme.categoryTones`): four cool tones (blue, teal, violet, sky), each with a fill, an arc and an icon ink, taken in order so neighbours differ. The name measures at least 12.4:1 on every fill, supporting text 5.1:1, and the icon 6.4:1 on its arc. No Tape Yellow and no status colour. This arc is the one place an icon sits on a coloured shape.
- The whole tile is one button named by the category. Focus adds a Pipe Blue tint.

### Available services row

Below the tiles, **Available services** ([`HomeServiceRow`](lib/features/services/widgets/home_service_row.dart)) shows up to ten live offerings, newest first, in one row that scrolls sideways and slides through the gutter to the screen edge. Each 216dp white card is one button: the service title (two lines), the provider's name, and the price in Pipe Blue with tabular figures, or **Quote Required** in `browseSecondary`. A card opens that provider's profile, where the service is added to the cart or quoted. The row takes its height from the tallest card, so text can grow. A mouse or trackpad can drag the row, and on the web and desktop a scrollbar sits under the cards. On a wide screen, where the page is capped at 480dp, the row is clipped to the page column so every card it shows can be grabbed. The whole section, heading included, is left out while loading or when there are no offerings. The heading says "Available", not "Popular" or "Top", because nothing ranks them.

Reuse [`ProviderTypeBadge`](lib/features/providers/widgets/provider_type_badge.dart) and [`ProviderRatingSummary`](lib/features/providers/widgets/provider_rating_summary.dart) across provider surfaces. Show a star, localized score, and review count together for a recorded score from 1 to 5 with a positive review count. Show **No reviews yet** for an explicitly recorded zero count and **Rating unavailable** for missing or invalid rating evidence. The fallback labels appear as text alone. Use claims about providers, prices, and services only when the product and its records support them.

**Contact links (DISC-2).** When an approved, active provider has saved a valid Telegram (`https://t.me/…`) or Messenger (`https://m.me/…`) link, the profile shows a **Contact links** section with one outlined `SpSecondaryButton` per link (**Message on Telegram**, **Message on Messenger**) in `browseControlBorder`, followed by a short caption saying the link opens outside ServicePilot. The button opens the saved link in the external app or browser. A missing, blank or malformed link shows no button, and with no usable links the section is hidden. If the device can't open the link, show `showSpError`. These are outlined, so the pinned **Continue to booking** stays the screen's one filled button. Opening a link never changes bookings, quotes or the cart, and it is not in-app chat.

Pair availability with text and an icon. Disable the profile action when `canAcceptBookings` is false. During the preview, place the booking limitation immediately above **Continue to booking** and repeat it on the handoff page. The action opens the selected provider's `/providers/:providerId/book` route.

## Cart

The cart holds fixed-price services from one provider. [Cart review](lib/features/cart/screens/cart_screen.dart) at `/cart` is a white `SpFlowPage` opened from the "Cart (n)" chip on the provider page. The chip has a 48dp target.

- Show the page header and a count of services, then the provider's name labelled **Provider**.
- List the items flat, separated by Hairline dividers with no cards. Each row shows the title, which can wrap, and the fixed price. When the quantity is above 1, show `2 × $25.00`. The line total sits at the trailing edge in tabular figures. Each row has a 48dp remove button with a tooltip.
- Put **Total** in Headline type, aligned with the line totals, then a neutral notice saying that no payment is taken in the app.
- An empty cart shows an `SpStatusHero` and an outlined **Browse services** button.
- Only homeowners can open `/cart`.
- Pin **Continue to checkout** as the cart's one filled button.

[Checkout](lib/features/cart/screens/cart_checkout_screen.dart) at `/cart/checkout` is the [booking request form](lib/features/bookings/screens/create_booking_screen.dart) titled **Checkout**. A read-only **Your services** section takes the place of the service picker: provider, lines and total, with no remove buttons. The job details, photo, address and time fields stay as they are. When the save succeeds, the cart empties and the **Request sent** page shows the booking reference, each service with its price, and the total. When the save fails, no receipt appears and the cart is kept. Cart problems that aren't tied to one field use `showSpError`.

## Quote requests

Quote-required offerings follow a separate flow from fixed-price cart checkout and booking scheduling.

- [Quote request form](lib/features/quotes/screens/create_quote_request_screen.dart) at `/providers/:providerId/quote?offeringId=...` is a white `SpFlowPage` opened from **Request a Quote** on a quote-required offering card.
- Show a `waiting` `SpNotice` explaining that no upfront charge applies, a summary block naming the selected offering and its **Quote Required** badge, and the shared [`ProblemDescriptionField`](lib/features/bookings/widgets/problem_photo_controls.dart) and [`ProblemPhotoStrip`](lib/features/bookings/widgets/problem_photo_controls.dart).
- Omit address, date/time, and checkout price controls; keep the cart untouched.
- On submit, navigate to [Quote request confirmation](lib/features/quotes/screens/quote_request_confirmation_screen.dart) (`/quotes/:quoteId/sent`) with a `waiting` `SpStatusHero`, [`QuoteStatusBadge`](lib/features/quotes/widgets/quote_status_badge.dart) (**Requested**), and flat Hairline-separated summary rows. [Quote request detail](lib/features/quotes/screens/quote_request_detail_screen.dart) (`/quotes/:quoteId`) tracks the live status.
- On the provider's **Quotes** tab, use [Quote requests](lib/features/quotes/widgets/provider_quote_list.dart) to open an [owned request](lib/features/quotes/screens/provider_quote_detail_screen.dart) (`/provider/quotes/:quoteId`). Use `SpFlowPage`, `QuoteStatusBadge`, and flat summary rows for the service, description, and quote status. Place any submitted photos below the summary and show a localized notice for an unavailable photo.
- **Send a price (QUOTE-3).** While a request is **Requested**, the provider detail adds a **Your price** `SpFormSection` below the summary with one `SpTextField` (USD, decimal keyboard, `45.00` placeholder) and pins **Send quote** as the filled button. The price follows the fixed-price rule: above zero with at most two decimals. Once the request is Quoted, the form goes away and the waiting notice and **Quoted price** row show what was sent.
- **Approve the price (QUOTE-4).** On a Quoted request the homeowner detail shows a brand `SpNotice` naming the provider and amount, a **Quoted price** row in tabular figures, and pins **Approve $85.00** as the filled button. After approval the row becomes **Approved price**, a success notice appears, and the pinned button becomes **Book a time**.
- **Book with the approved quote (QUOTE-5).** [Quote booking](lib/features/quotes/screens/quote_booking_screen.dart) at `/quotes/:quoteId/book` asks only for where and when, reusing the booking form's address field and the shared [appointment fields](lib/features/bookings/widgets/appointment_fields.dart) (date and time row, map pin). The approved price sits in a flat row under the header and a neutral notice says no payment is taken in the app. The service, details, photos, provider and price come from the quote. A quote that is not approved, belongs to someone else or is already booked shows an `SpStatusHero` with the reason instead of the form; a booked quote links to its booking. Submitting replaces the step with the usual booking-sent page.
- The homeowner and provider **Quotes** tabs show the latest 20 quote requests first. Use an outlined **Show older quote requests** button when more records are available. Keep provider decisions live as the list expands.

## Technician jobs

A company technician's **Jobs** tab lists the jobs assigned to them (TECHJOB-1). The [job list](lib/features/bookings/widgets/technician_job_list.dart) follows the BOOK-4 [provider list](lib/features/bookings/widgets/provider_booking_list.dart): a **My assigned jobs** heading, then one white card per job, soonest first. Each card is one tap target showing the service title, the `StatusBadge`, the appointment time and the address. An empty list shows a neutral `SpNotice`, and a load failure shows a danger notice with **Try again**. The home drops the "coming soon" notice once a technician can see jobs.

[Job details](lib/features/bookings/screens/technician_job_detail_screen.dart) at `/technician/jobs/:bookingId` uses the provider detail layout: the service title as the page header, the status badge, then one flat card of label-over-value rows for the appointment, service address, service and problem description. Technicians don't see the price or the homeowner's details. Only Assigned and In Progress jobs open. A job that isn't the technician's own active job shows a neutral **unavailable** notice and nothing from the booking. Only company technicians can open `/technician/jobs`.

## Platform administration

Active Platform Admins open catalog and support tools from the **Tools** tab of the [Platform Admin Dashboard](lib/shared/home/admin_home.dart) via secondary outlined actions (`SpSecondaryButton`), grouped under **Support** and **Service catalog**. [Add service category](lib/features/admin/screens/admin_add_category_screen.dart) at `/admin/categories/new` follows [Find an account](lib/features/admin/screens/admin_support_lookup_screen.dart): a white `SpFlowPage` with `SpPageHeader`, flat `SpTextField` inputs for category name (up to 100 characters) and description (up to 500 characters), selectable icon chips defaulting to `tools`, an inline `danger` `SpNotice` for submission errors, one pinned primary **Save category** button, and a `success` `showSpResultSheet` on save before returning to `/home/admin`. Inactive or non-admin accounts are redirected or shown a `danger` `SpStatusHero` with no form access.

**Find a booking** at `/admin/bookings/lookup` shares the account lookup form. Search by exact booking ID with a pinned **Search** button. The read-only summary shows the booking ID, provider, and localized status in an `SpFormSection`. Use a neutral `SpNotice` for an unknown ID and a danger notice when a search fails.

**Edit a category (ADM-5).** **Edit service categories** on the Tools tab opens [the category list](lib/features/admin/screens/admin_category_list_screen.dart) at `/admin/categories`. It is a white `SpFlowPage` with the active categories in flat rows separated by Hairline dividers, with no cards. Each row is one 48dp-plus tap target showing the category icon, the name, two lines of description and a Pipe Blue edit icon, and it is announced as "Edit {name}". Loading, empty (neutral `SpNotice`) and load-failure (danger notice plus **Try again**) states follow the technician job list. [Edit category](lib/features/admin/screens/admin_edit_category_screen.dart) at `/admin/categories/:categoryId/edit` reuses the add form's name and description fields, prefilled with the stored text, and adds a neutral notice saying the category keeps its ID so its providers and services stay linked. **Save changes** is the one filled button and stays disabled until the text differs from what is stored. Field errors appear under the fields. Duplicate-name, denied and failed saves show an inline `danger` notice and change nothing. A saved edit shows a `success` result sheet, then returns to the list. An unknown category shows a neutral `SpStatusHero` with no form. Only the name and description change; the icon, provider count, active flag and popular services are left as stored.

## Reviewing UI changes

1. Start from the closest implemented screen. Reuse its `AppTheme` tokens and shared widgets. If a new pattern is needed, document it here with the same change and check any other screens that use the affected theme or component.
2. Put customer-facing UI copy in the [English](lib/l10n/app_en.arb) and [Khmer](lib/l10n/app_km.arb) localization files. Use placeholders and plural forms in localized messages. Check wrapping, mixed-script content, the keyboard, and pinned actions on narrow screens.
3. Verify affected loading, empty, error, and disabled states. Use at least 48dp touch targets, visible focus, 4.5:1 text contrast, and 3:1 for meaningful control boundaries. Check that assistive technology can identify the action or state.
4. For discovery changes, use the [preview tests](test/features/providers/provider_browse_test.dart) as the reference for English and Khmer at 320dp and 360dp with 100% and 130% text scaling. Include screenshots of changed screens and verification results in the PR. Record device checks separately from widget-test results.

## Do's and Don'ts

### Do:
- **Do** take every colour, size and radius from `AppTheme` and the `Sp*` widgets; extend those files before styling a one-off.
- **Do** give each screen one job, one Display heading and one filled button.
- **Do** put labels above fields and show an example in the placeholder.
- **Do** write errors that say what is wrong and what to do.
- **Do** keep targets at 48dp and test at 130% font scale on a 360dp-wide phone.
- **Do** use Tape Yellow for waiting states with an icon and a sentence.

### Don't:
- **Don't** bring back a dark canvas, an orange accent, gradients, glows or blur.
- **Don't** box field groups in cards, or nest a card inside a card.
- **Don't** put a small uppercase label above a heading, or decorate with icons in coloured circles (the [category tile](#category-tiles) arc is the one exception).
- **Don't** use Tape Yellow or Ink Muted for text that must be read.
- **Don't** call `GoogleFonts`, write hex colours, or hard-code readable text in feature code.
- **Don't** reuse Grab's or Orkun's colours, logos, illustrations, product names or copy.
- **Don't** imply features that are out of scope: no payment form, live map, in-app chat or auto-assign control.
