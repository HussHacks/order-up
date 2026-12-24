from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from pptx.oxml.ns import qn

# Colors matching the app theme
ORANGE = RGBColor(0xFF, 0x6B, 0x35)   # primaryColor
BLUE = RGBColor(0x00, 0x4E, 0x89)     # secondaryColor
AMBER = RGBColor(0xFF, 0xD2, 0x3E)    # accentColor
DARK = RGBColor(0x1A, 0x1A, 0x2E)     # textPrimaryColor
GRAY = RGBColor(0x6B, 0x72, 0x80)     # textSecondaryColor
LIGHT = RGBColor(0xF8, 0xF9, 0xFA)    # backgroundColor
GREEN = RGBColor(0x10, 0xB9, 0x81)    # successColor
WHITE = RGBColor(0xFF, 0xFF, 0xFF)

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)

blank_layout = prs.slide_layouts[6]

def add_slide():
    return prs.slides.add_slide(blank_layout)

def add_rect(slide, left, top, width, height, color, line_color=None):
    shape = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, left, top, width, height)
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    if line_color:
        shape.line.color.rgb = line_color
        shape.line.width = Pt(1)
    else:
        shape.line.fill.background()
    shape.shadow.inherit = False
    return shape

def add_text(slide, left, top, width, height, text, size=14, color=DARK, bold=False, align=PP_ALIGN.LEFT, font='Calibri'):
    box = slide.shapes.add_textbox(left, top, width, height)
    tf = box.text_frame
    tf.word_wrap = True
    lines = text.split('\n')
    for i, line in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.alignment = align
        run = p.add_run()
        run.text = line
        run.font.size = Pt(size)
        run.font.bold = bold
        run.font.color.rgb = color
        run.font.name = font
    return box

def add_bullet(slide, left, top, width, height, items, size=14, color=DARK, bullet_color=ORANGE, font='Calibri'):
    box = slide.shapes.add_textbox(left, top, width, height)
    tf = box.text_frame
    tf.word_wrap = True
    for i, item in enumerate(items):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        run = p.add_run()
        run.text = "\u25AA  " + item
        run.font.size = Pt(size)
        run.font.color.rgb = color
        run.font.name = font
        # bullet color
        pPr = p._pPr if p._pPr is not None else p.get_or_add_pPr()
        buClr = pPr.makeelement(qn('a:buClr'), {})
        srgb = pPr.makeelement(qn('a:srgbClr'), {'val': '%02X%02X%02X' % (bullet_color[0], bullet_color[1], bullet_color[2])})
        buClr.append(srgb)
        pPr.append(buClr)
        buSzPct = pPr.makeelement(qn('a:buSzPct'), {'val': '80000'})
        pPr.append(buSzPct)
        buFont = pPr.makeelement(qn('a:buFont'), {'typeface': font})
        pPr.append(buFont)
    return box

def add_code_block(slide, left, top, width, height, code_lines, size=11, bg=LIGHT):
    box = slide.shapes.add_textbox(left, top, width, height)
    tf = box.text_frame
    tf.word_wrap = True
    for i, line in enumerate(code_lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        run = p.add_run()
        run.text = line
        run.font.size = Pt(size)
        run.font.color.rgb = DARK
        run.font.name = 'Consolas'
    return box

def header(slide, title, subtitle=None):
    add_rect(slide, 0, 0, prs.slide_width, Inches(1.1), ORANGE)
    add_rect(slide, 0, Inches(1.1), prs.slide_width, Inches(0.06), AMBER)
    add_text(slide, Inches(0.5), Inches(0.15), Inches(12), Inches(0.6), title, size=30, color=WHITE, bold=True)
    if subtitle:
        add_text(slide, Inches(0.5), Inches(0.75), Inches(12), Inches(0.35), subtitle, size=16, color=RGBColor(0xFF, 0xE5, 0xD2))

def footer(slide, page_num):
    add_rect(slide, 0, prs.slide_height - Inches(0.4), prs.slide_width, Inches(0.4), DARK)
    add_text(slide, Inches(0.5), prs.slide_height - Inches(0.35), Inches(10), Inches(0.3), "Order Up - Food Ordering App | Project Presentation", size=10, color=WHITE)
    add_text(slide, prs.slide_width - Inches(1), prs.slide_height - Inches(0.35), Inches(0.5), Inches(0.3), str(page_num), size=10, color=WHITE, align=PP_ALIGN.RIGHT)

# ============================================================
# Slide 1: Title
# ============================================================
s = add_slide()
add_rect(s, 0, 0, prs.slide_width, prs.slide_height, DARK)
add_rect(s, 0, Inches(4.5), prs.slide_width, Inches(0.08), ORANGE)
add_text(s, Inches(1), Inches(1.5), Inches(11), Inches(1.5), "Order Up", size=60, color=WHITE, bold=True, align=PP_ALIGN.CENTER)
add_text(s, Inches(1), Inches(2.9), Inches(11), Inches(0.6), "Flutter Food Ordering Application", size=24, color=AMBER, align=PP_ALIGN.CENTER)
add_text(s, Inches(1), Inches(3.6), Inches(11), Inches(0.5), "Complete Project Code Walkthrough", size=18, color=WHITE, align=PP_ALIGN.CENTER)
add_text(s, Inches(1), Inches(4.9), Inches(11), Inches(1.5), "\nBuilt with Flutter 3.47.6 + Firebase\nFirebase Auth + Cloud Firestore\nProvider State Management\nMaterial Design 3 UI", size=16, color=RGBColor(0xCC, 0xCC, 0xCC), align=PP_ALIGN.CENTER)
add_text(s, Inches(1), Inches(6.8), Inches(11), Inches(0.5), "Presented by: Student Project | GitHub: HussHacks/order-up", size=12, color=GRAY, align=PP_ALIGN.CENTER)

# ============================================================
# Slide 2: Table of Contents
# ============================================================
s = add_slide()
header(s, "Table of Contents", "What we'll cover in this walkthrough")
add_bullet(s, Inches(0.8), Inches(1.6), Inches(11.5), Inches(5), [
    "Project Overview & Architecture",
    "Firebase Setup & Configuration",
    "Authentication (Login/Sign Up)",
    "Home Screen & Product Catalog",
    "Cart & Checkout Flow",
    "Order Confirmation & History",
    "Providers & State Management",
    "Services (Firebase Integration)",
    "Data Models",
    "Theme & UI Components",
    "How to Run the App",
], size=18)
footer(s, 2)

# ============================================================
# Slide 3: Project Overview
# ============================================================
s = add_slide()
header(s, "Project Overview", "Order Up - Food Ordering Application")
add_rect(s, Inches(0.5), Inches(1.6), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(0.8), Inches(1.8), Inches(5.5), Inches(0.4), "What it does", size=18, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(2.3), Inches(5.5), Inches(3.8), [
    "Users can sign up and log in with email/password",
    "Browse food items by category (Burgers, Pizza, Chinese, Indian, etc.)",
    "Add items to cart with quantity control",
    "Place orders with delivery address and payment method",
    "View order confirmation with order ID and total",
    "Track order history in profile",
    "Mark items as favorites",
], size=14)
add_rect(s, Inches(6.8), Inches(1.6), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(7.1), Inches(1.8), Inches(5.5), Inches(0.4), "Tech Stack", size=18, color=ORANGE, bold=True)
add_bullet(s, Inches(7.1), Inches(2.3), Inches(5.5), Inches(3.8), [
    "Flutter 3.47.6 (Dart 3.13.5)",
    "Firebase Authentication",
    "Cloud Firestore Database",
    "Provider for state management",
    "Material Design 3",
    "Google Fonts (Poppins)",
    "Cached network images",
], size=14)
footer(s, 3)

# ============================================================
# Slide 4: Firebase Setup
# ============================================================
s = add_slide()
header(s, "Firebase Configuration", "Connecting the app to the cloud")
add_text(s, Inches(0.5), Inches(1.5), Inches(12), Inches(0.4), "firebase_options.dart - Contains the Firebase project credentials:", size=16, color=ORANGE, bold=True)
add_code_block(s, Inches(0.5), Inches(2.0), Inches(12.3), Inches(2.2), [
    "class DefaultFirebaseOptions {",
    "  static FirebaseOptions get currentPlatform {",
    "    if (kIsWeb) {",
    "      return const FirebaseOptions(",
    "        apiKey: 'AIzaSyCNnUQFChQjZ7lisSiDbcokRuswIH5BZis',",
    "        authDomain: 'order-up-92a1a.firebaseapp.com',",
    "        projectId: 'order-up-92a1a',",
    "        storageBucket: 'order-up-92a1a.firebasestorage.app',",
    "        messagingSenderId: '796235784026',",
    "        appId: '1:796235784026:web:0a944354fbaf416a299d63',",
    "      );",
    "    }",
    "  }",
    "}",
], size=12)
add_bullet(s, Inches(0.5), Inches(4.4), Inches(12.3), Inches(2.5), [
    "Firebase project: order-up-92a1a",
    "Authentication: Email/Password enabled",
    "Firestore Database: Test mode enabled",
    "main.dart initializes Firebase with Firebase.initializeApp()",
    "FirebaseService() singleton provides auth, firestore, and storage instances",
], size=14)
footer(s, 4)

# ============================================================
# Slide 5: Authentication
# ============================================================
s = add_slide()
header(s, "Authentication System", "Login & Sign Up with Firebase Auth")
add_rect(s, Inches(0.5), Inches(1.5), Inches(6), Inches(2.2), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(5.5), Inches(0.4), "login_screen.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(2.2), Inches(5.5), Inches(1.4), [
    "Email + password validation",
    "Forgot password reset dialog",
    "Calls authProvider.signIn()",
    "Navigates to SignupScreen if no account",
], size=12)
add_rect(s, Inches(6.8), Inches(1.5), Inches(6), Inches(2.2), LIGHT)
add_text(s, Inches(7.1), Inches(1.7), Inches(5.5), Inches(0.4), "signup_screen.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(7.1), Inches(2.2), Inches(5.5), Inches(1.4), [
    "Full name, email, phone, password fields",
    "Password min 6 characters validation",
    "Email regex validation",
    "Creates user document in Firestore",
], size=12)
add_rect(s, Inches(0.5), Inches(3.9), Inches(12.3), Inches(2.4), LIGHT)
add_text(s, Inches(0.8), Inches(4.1), Inches(11.5), Inches(0.4), "auth_provider.dart - State management for authentication", size=16, color=ORANGE, bold=True)
add_code_block(s, Inches(0.8), Inches(4.6), Inches(11.5), Inches(1.5), [
    "Future<bool> signIn({required email, required password}) async {",
    "  await _authService.signIn(email: email, password: password);",
    "  return true;",
    "}",
    "",
    "Future<bool> signUp({...}) async {",
    "  await _authService.signUp(email, password, name, phone);",
    "  return true;",
    "}",
], size=11)
footer(s, 5)

# ============================================================
# Slide 6: Home Screen
# ============================================================
s = add_slide()
header(s, "Home Screen", "Product catalog and category browsing")
add_rect(s, Inches(0.5), Inches(1.5), Inches(12.3), Inches(1.6), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(11.5), Inches(0.4), "home_screen.dart - Main product listing page", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(2.2), Inches(11.5), Inches(0.9), [
    "Welcome message with user name from AuthProvider",
    "Search bar that navigates to SearchScreen",
    "Category chips for filtering products",
    "Popular products grid with ProductCard widgets",
], size=13)
add_rect(s, Inches(0.5), Inches(3.3), Inches(6), Inches(3), LIGHT)
add_text(s, Inches(0.8), Inches(3.5), Inches(5.5), Inches(0.4), "Key Widgets", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(4.0), Inches(5.5), Inches(2.2), [
    "ProductCard - displays food item with image, price, add button",
    "CategoryChip - filterable category pills",
    "Search bar with tune/filter icon",
], size=12)
add_rect(s, Inches(6.8), Inches(3.3), Inches(6), Inches(3), LIGHT)
add_text(s, Inches(7.1), Inches(3.5), Inches(5.5), Inches(0.4), "product_provider.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(7.1), Inches(4.0), Inches(5.5), Inches(2.2), [
    "Listens to Firestore products stream",
    "Filters by selected category",
    "Tracks popular products (isPopular=true)",
    "Searches across name, description, tags",
], size=12)
footer(s, 6)

# ============================================================
# Slide 7: Cart & Checkout
# ============================================================
s = add_slide()
header(s, "Cart & Checkout Flow", "Adding items and placing orders")
add_rect(s, Inches(0.5), Inches(1.5), Inches(6), Inches(5), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(5.5), Inches(0.4), "cart_screen.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(2.2), Inches(5.5), Inches(4.2), [
    "Lists all cart items with images",
    "Increment/decrement quantity",
    "Remove item from cart",
    "Shows subtotal, delivery fee ($2.99), tax (8%), total",
    "Proceed to Checkout button",
], size=13)
add_rect(s, Inches(6.8), Inches(1.5), Inches(6), Inches(5), LIGHT)
add_text(s, Inches(7.1), Inches(1.7), Inches(5.5), Inches(0.4), "checkout_screen.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(7.1), Inches(2.2), Inches(5.5), Inches(4.2), [
    "Delivery address input (required)",
    "Payment method: Cash on Delivery, Credit/Debit Card, Mobile Wallet",
    "Special instructions (optional)",
    "Order summary with total",
    "Green 'Finish Order' button",
    "Calls orderProvider.placeOrder()",
    "On success: clears cart, navigates to OrderConfirmationScreen",
], size=13)
footer(s, 7)

# ============================================================
# Slide 8: Order Confirmation
# ============================================================
s = add_slide()
header(s, "Order Confirmation", "Order placed successfully")
add_rect(s, Inches(0.5), Inches(1.5), Inches(6), Inches(4.5), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(5.5), Inches(0.4), "order_confirmation_screen.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(2.2), Inches(5.5), Inches(3.6), [
    "Green check circle icon",
    "'Order Placed!' title",
    "Order ID (first 8 chars, uppercase)",
    "Total amount",
    "Estimated delivery: 30-45 min",
    "'Back to Home' button with pushAndRemoveUntil",
], size=14)
add_rect(s, Inches(6.8), Inches(1.5), Inches(6), Inches(4.5), LIGHT)
add_text(s, Inches(7.1), Inches(1.7), Inches(5.5), Inches(0.4), "order_service.dart - createOrder()", size=16, color=ORANGE, bold=True)
add_code_block(s, Inches(7.1), Inches(2.3), Inches(5.5), Inches(3.5), [
    "final orderId = _uuid.v4();",
    "await ordersCollection.doc(orderId).set(order.toMap());",
    "await addOrderToUser(user.uid, orderId);",
    "return orderId;",
], size=11)
footer(s, 8)

# ============================================================
# Slide 9: Order History
# ============================================================
s = add_slide()
header(s, "Order History & Profile", "View past orders and user profile")
add_rect(s, Inches(0.5), Inches(1.5), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(5.5), Inches(0.4), "order_history_screen.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(2.2), Inches(5.5), Inches(3.9), [
    "Lists user's past orders from Firestore",
    "Shows order ID, status, total, date",
    "Status badges (Pending, Confirmed, Delivered, etc.)",
    "Ordered by createdAt descending",
], size=13)
add_rect(s, Inches(6.8), Inches(1.5), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(7.1), Inches(1.7), Inches(5.5), Inches(0.4), "profile_screen.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(7.1), Inches(2.2), Inches(5.5), Inches(3.9), [
    "Displays user name, email, phone",
    "Edit profile functionality",
    "Sign out button",
    "Favorites list",
], size=13)
footer(s, 9)

# ============================================================
# Slide 10: Providers
# ============================================================
s = add_slide()
header(s, "Providers - State Management", "Provider pattern for reactive UI")
add_rect(s, Inches(0.5), Inches(1.5), Inches(12.3), Inches(4.8), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(11.5), Inches(0.4), "main.dart wraps everything in MultiProvider:", size=16, color=ORANGE, bold=True)
add_code_block(s, Inches(0.8), Inches(2.2), Inches(11.5), Inches(0.8), [
    "MultiProvider(providers: [",
    "  ChangeNotifierProvider(create: (_) => AuthProvider()),",
    "  ChangeNotifierProvider(create: (_) => CartProvider()),",
    "  ChangeNotifierProvider(create: (_) => ProductProvider()),",
    "  ChangeNotifierProvider(create: (_) => OrderProvider()),",
    "])",
], size=12)
add_bullet(s, Inches(0.8), Inches(3.4), Inches(11.5), Inches(2.8), [
    "AuthProvider - user login state, sign up, sign in, profile updates, favorites",
    "CartProvider - cart items, quantities, subtotal, delivery fee, tax, total",
    "ProductProvider - product list, categories, popular items, search filtering",
    "OrderProvider - order history, place order, order loading state",
], size=14)
footer(s, 10)

# ============================================================
# Slide 11: Services
# ============================================================
s = add_slide()
header(s, "Services - Firebase Integration", "Business logic and database operations")
add_rect(s, Inches(0.5), Inches(1.5), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(5.5), Inches(0.4), "product_service.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(2.2), Inches(5.5), Inches(2.4), [
    "getProducts() - stream of available products",
    "getProductsByCategory() - filtered by category",
    "getPopularProducts() - isPopular=true items",
    "searchProducts() - text search across fields",
    "addProduct() - admin add new item",
], size=12)
add_rect(s, Inches(6.8), Inches(1.5), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(7.1), Inches(1.7), Inches(5.5), Inches(0.4), "order_service.dart & auth_service.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(7.1), Inches(2.2), Inches(5.5), Inches(2.4), [
    "createOrder() - writes order to Firestore",
    "getUserOrders() - stream of user's orders",
    "signIn()/signUp() - Firebase Auth",
    "addOrderToUser() - links order to user doc",
    "getUserData() - fetch user profile",
], size=12)
footer(s, 11)

# ============================================================
# Slide 12: Data Models
# ============================================================
s = add_slide()
header(s, "Data Models", "Dart classes for app data structures")
add_rect(s, Inches(0.5), Inches(1.5), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(5.5), Inches(0.4), "product_model.dart", size=16, color=ORANGE, bold=True)
add_code_block(s, Inches(0.8), Inches(2.2), Inches(5.5), Inches(3.9), [
    "class ProductModel {",
    "  String id, name, description, imageUrl, category;",
    "  double price, rating;",
    "  int preparationTime, reviewCount;",
    "  List<String> tags;",
    "  bool isPopular, isAvailable;",
    "  fromMap(), toMap()",
    "}",
], size=11)
add_rect(s, Inches(6.8), Inches(1.5), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(7.1), Inches(1.7), Inches(5.5), Inches(0.4), "order_model.dart & cart_item_model.dart", size=16, color=ORANGE, bold=True)
add_code_block(s, Inches(7.1), Inches(2.2), Inches(5.5), Inches(3.9), [
    "enum OrderStatus { pending, confirmed, preparing, delivered, cancelled }",
    "",
    "class OrderModel {",
    "  String id, userId, deliveryAddress, paymentMethod;",
    "  List<CartItemModel> items;",
    "  double subtotal, tax, total;",
    "  DateTime createdAt;",
    "  OrderStatus status;",
    "}",
    "",
    "class CartItemModel {",
    "  String id; ProductModel product; int quantity;",
    "  double get totalPrice => price * quantity;",
    "}",
], size=10)
footer(s, 12)

# ============================================================
# Slide 13: Theme
# ============================================================
s = add_slide()
header(s, "Theme & UI Design", "AppTheme - Consistent design system")
add_rect(s, Inches(0.5), Inches(1.5), Inches(12.3), Inches(4.8), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(11.5), Inches(0.4), "app_theme.dart - Material Design 3 theme with Poppins font", size=16, color=ORANGE, bold=True)
add_rect(s, Inches(0.8), Inches(2.2), Inches(2.2), Inches(1.2), ORANGE)
add_text(s, Inches(0.8), Inches(2.4), Inches(2.2), Inches(0.8), "Primary\n#FFFF6B35", size=12, color=WHITE, bold=True, align=PP_ALIGN.CENTER)
add_rect(s, Inches(3.2), Inches(2.2), Inches(2.2), Inches(1.2), BLUE)
add_text(s, Inches(3.2), Inches(2.4), Inches(2.2), Inches(0.8), "Secondary\n#FF004E89", size=12, color=WHITE, bold=True, align=PP_ALIGN.CENTER)
add_rect(s, Inches(5.6), Inches(2.2), Inches(2.2), Inches(1.2), AMBER)
add_text(s, Inches(5.6), Inches(2.4), Inches(2.2), Inches(0.8), "Accent\n#FFFFD23E", size=12, color=DARK, bold=True, align=PP_ALIGN.CENTER)
add_rect(s, Inches(8.0), Inches(2.2), Inches(2.2), Inches(1.2), GREEN)
add_text(s, Inches(8.0), Inches(2.4), Inches(2.2), Inches(0.8), "Success\n#FF10B981", size=12, color=WHITE, bold=True, align=PP_ALIGN.CENTER)
add_rect(s, Inches(10.4), Inches(2.2), Inches(2.2), Inches(1.2), RGBColor(0xEF, 0x44, 0x44))
add_text(s, Inches(10.4), Inches(2.4), Inches(2.2), Inches(0.8), "Error\n#FFEF4444", size=12, color=WHITE, bold=True, align=PP_ALIGN.CENTER)
add_bullet(s, Inches(0.8), Inches(3.8), Inches(11.5), Inches(2.2), [
    "ColorScheme.light with primary, secondary, tertiary colors",
    "GoogleFonts.poppins throughout the app",
    "ElevatedButtonTheme with 14px border radius",
    "InputDecorationTheme with filled white inputs",
    "CardTheme with elevation and rounded corners",
    "BottomNavigationBar with badge support for cart count",
], size=14)
footer(s, 13)

# ============================================================
# Slide 14: Widgets
# ============================================================
s = add_slide()
header(s, "Reusable Widgets", "Custom UI components")
add_rect(s, Inches(0.5), Inches(1.5), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(5.5), Inches(0.4), "product_card.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(0.8), Inches(2.2), Inches(5.5), Inches(2.4), [
    "Displays product image with CachedNetworkImage",
    "Product name, price, category",
    "Add to cart button",
    "Popular tag indicator",
], size=13)
add_rect(s, Inches(6.8), Inches(1.5), Inches(6), Inches(4.8), LIGHT)
add_text(s, Inches(7.1), Inches(1.7), Inches(5.5), Inches(0.4), "category_chip.dart & custom_text_field.dart", size=16, color=ORANGE, bold=True)
add_bullet(s, Inches(7.1), Inches(2.2), Inches(5.5), Inches(2.4), [
    "CategoryChip - selectable filter pill with isSelected state",
    "CustomTextField - styled text input with validation",
    "food_image.dart - placeholder image widget",
], size=13)
footer(s, 14)

# ============================================================
# Slide 15: How to Run
# ============================================================
s = add_slide()
header(s, "How to Run the App", "Start.bat - One-click launcher")
add_rect(s, Inches(0.5), Inches(1.5), Inches(12.3), Inches(4.5), LIGHT)
add_text(s, Inches(0.8), Inches(1.7), Inches(11.5), Inches(0.4), "Start.bat - Double-click to launch:", size=16, color=ORANGE, bold=True)
add_code_block(s, Inches(0.8), Inches(2.2), Inches(11.5), Inches(2.0), [
    "flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080",
    "",
    "Wait for server to start, then:",
    "PC:    http://127.0.0.1:8080",
    "Phone: http://<YOUR_WIFI_IP>:8080  (same WiFi)",
], size=14)
add_bullet(s, Inches(0.8), Inches(4.4), Inches(11.5), Inches(1.4), [
    "First run takes a few minutes to compile Flutter web",
    "Phone and PC must be on the same WiFi network",
    "Firebase must be configured (Authentication + Firestore enabled)",
    "Run seed_firestore.html to populate food data in Firestore",
], size=14)
footer(s, 15)

# ============================================================
# Slide 16: Summary
# ============================================================
s = add_slide()
add_rect(s, 0, 0, prs.slide_width, prs.slide_height, DARK)
add_rect(s, 0, Inches(4.5), prs.slide_width, Inches(0.08), ORANGE)
add_text(s, Inches(1), Inches(1.2), Inches(11), Inches(1), "Project Complete!", size=48, color=WHITE, bold=True, align=PP_ALIGN.CENTER)
add_text(s, Inches(1), Inches(2.2), Inches(11), Inches(0.6), "Order Up - Food Ordering App", size=24, color=AMBER, align=PP_ALIGN.CENTER)
add_bullet(s, Inches(1), Inches(3.0), Inches(11), Inches(1.4), [
    "Firebase Auth + Firestore integrated",
    "Full cart & checkout flow with Finish Order button",
    "Order confirmation and history",
    "Responsive Material Design 3 UI",
], size=16, color=WHITE)
add_text(s, Inches(1), Inches(5.5), Inches(11), Inches(0.6), "GitHub: https://github.com/HussHacks/order-up", size=16, color=WHITE, align=PP_ALIGN.CENTER)
add_text(s, Inches(1), Inches(6.5), Inches(11), Inches(0.5), "Good luck with your presentation!", size=14, color=GRAY, align=PP_ALIGN.CENTER)

prs.save("D:\prof project\order_up\Order_Up_Project_Presentation.pptx")
print("PPTX created successfully!")