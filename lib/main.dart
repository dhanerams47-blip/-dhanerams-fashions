import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const DhaneramsDemoApp());

const maroon = Color(0xFF651526);
const gold = Color(0xFFC9A45B);
const ivory = Color(0xFFFFF8ED);

class DhaneramsDemoApp extends StatefulWidget {
  const DhaneramsDemoApp({super.key});
  @override
  State<DhaneramsDemoApp> createState() => _DhaneramsDemoAppState();
}

class _DhaneramsDemoAppState extends State<DhaneramsDemoApp> {
  bool telugu = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (!mounted) return;
      setState(() => telugu = prefs.getBool('telugu') ?? false);
    });
  }

  Future<void> _setLanguage(bool value) async {
    setState(() => telugu = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('telugu', value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dhanerams Fashions Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: ivory,
        colorScheme: ColorScheme.fromSeed(seedColor: maroon, primary: maroon, secondary: gold),
        appBarTheme: const AppBarTheme(backgroundColor: maroon, foregroundColor: Colors.white),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 1,
        ),
      ),
      home: StoreShell(
        telugu: telugu,
        onLanguageChanged: _setLanguage,
      ),
    );
  }
}

class Product {
  final String id, name, teName, category, description;
  final int price;
  final IconData icon;
  const Product(this.id, this.name, this.teName, this.category, this.price, this.description, this.icon);
}

const catalog = <Product>[
  Product('p1', 'Classic Cotton Kurti', 'క్లాసిక్ కాటన్ కుర్తీ', 'Women', 899, 'Comfortable everyday cotton kurti. Demonstration listing only.', Icons.checkroom),
  Product('p2', 'Festive Silk Saree', 'ఫెస్టివ్ సిల్క్ చీర', 'Women', 2499, 'Elegant festive saree. Demonstration listing only.', Icons.auto_awesome),
  Product('p3', 'Men’s Casual Shirt', 'పురుషుల క్యాజువల్ షర్ట్', 'Men', 1099, 'Smart casual shirt for everyday wear. Demonstration listing only.', Icons.shopping_bag),
  Product('p4', 'Kids Ethnic Set', 'పిల్లల ఎత్నిక్ సెట్', 'Kids', 1299, 'Festive ethnic set for kids. Demonstration listing only.', Icons.child_care),
  Product('p5', 'Everyday Leggings', 'డైలీ లెగ్గింగ్స్', 'Women', 499, 'Stretchable everyday leggings. Demonstration listing only.', Icons.checkroom),
  Product('p6', 'Men’s Kurta', 'పురుషుల కుర్తా', 'Men', 1599, 'Traditional kurta for celebrations. Demonstration listing only.', Icons.person),
  Product('p7', 'Women’s Handbag', 'మహిళల హ్యాండ్‌బ్యాగ్', 'Accessories', 1199, 'A sample fashion accessory listing.', Icons.shopping_bag),
  Product('p8', 'Kids Casual Wear', 'పిల్లల క్యాజువల్ దుస్తులు', 'Kids', 699, 'Comfortable kids casual wear. Demonstration listing only.', Icons.child_friendly),
];

class StoreShell extends StatefulWidget {
  final bool telugu;
  final ValueChanged<bool> onLanguageChanged;
  const StoreShell({super.key, required this.telugu, required this.onLanguageChanged});
  @override
  State<StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<StoreShell> {
  int tab = 0;
  String category = 'All';
  String query = '';
  final Map<String, int> cart = {};
  final Set<String> wishlist = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final cartData = prefs.getString('cart');
    final wishlistData = prefs.getString('wishlist');
    setState(() {
      if (cartData != null) {
        final decoded = jsonDecode(cartData) as Map<String, dynamic>;
        cart
          ..clear()
          ..addEntries(decoded.entries
              .where((entry) => catalog.any((p) => p.id == entry.key))
              .map((entry) => MapEntry(entry.key, entry.value as int)));
      }
      if (wishlistData != null) {
        wishlist
          ..clear()
          ..addAll((jsonDecode(wishlistData) as List<dynamic>).cast<String>());
      }
      _loaded = true;
    });
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart', jsonEncode(cart));
  }

  Future<void> _saveWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('wishlist', jsonEncode(wishlist.toList()));
  }

  String t(String en, String te) => widget.telugu ? te : en;
  int get cartCount => cart.values.fold(0, (a, b) => a + b);
  int get cartTotal => cart.entries.fold(0, (sum, e) {
    final p = catalog.firstWhere((p) => p.id == e.key);
    return sum + p.price * e.value;
  });

  @override
  Widget build(BuildContext context) {
    final pages = [_home(), _shop(), _wishlistPage(), _cartPage(), _profilePage()];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/dhanerams_logo.png',
              height: 38,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'DHANERAMS FASHIONS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .6,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => widget.onLanguageChanged(!widget.telugu),
            child: Text(widget.telugu ? 'EN' : 'తెలుగు', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Column(children: [
        Container(
          width: double.infinity,
          color: const Color(0xFFFFE9C7),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
          child: Text(
            t('DEMO VERSION • Sample products only • No real orders or payments',
              'డెమో వెర్షన్ • నమూనా ఉత్పత్తులు మాత్రమే • నిజమైన ఆర్డర్లు లేదా చెల్లింపులు లేవు'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: maroon, fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 360),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(.018, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(tab),
              child: _loaded
                  ? pages[tab]
                  : const Center(child: CircularProgressIndicator()),
            ),
          ),
        ),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: Colors.white,
        indicatorColor: gold.withOpacity(.22),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: t('Home', 'హోమ్')),
          NavigationDestination(icon: const Icon(Icons.grid_view), label: t('Shop', 'షాప్')),
          NavigationDestination(icon: Badge(isLabelVisible: wishlist.isNotEmpty, label: Text('${wishlist.length}'), child: const Icon(Icons.favorite_border)), label: t('Saved', 'సేవ్')),
          NavigationDestination(icon: Badge(isLabelVisible: cartCount > 0, label: Text('$cartCount'), child: const Icon(Icons.shopping_bag_outlined)), label: t('Cart', 'కార్ట్')),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: t('Profile', 'ప్రొఫైల్')),
        ],
      ),
    );
  }

  Widget _home() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: maroon, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('STYLE • ELEGANCE • TRUST', style: TextStyle(color: gold, letterSpacing: 1.4, fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text(t('Discover your style.', 'మీ స్టైల్‌ను కనుగొనండి.'), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 7),
        Text(t('Fashion inspiration for every occasion.', 'ప్రతి సందర్భానికి ఫ్యాషన్ కలెక్షన్లు.'), style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 15),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: maroon),
          onPressed: () => setState(() => tab = 1),
          child: Text(t('Explore collection', 'కలెక్షన్ చూడండి')),
        ),
      ]),
    ),
    const SizedBox(height: 22),
    _heading(t('Shop by category', 'విభాగాల వారీగా కొనండి')),
    const SizedBox(height: 10),
    Wrap(spacing: 8, runSpacing: 8, children: [
      for (final c in ['All', 'Women', 'Men', 'Kids', 'Accessories'])
        ChoiceChip(label: Text(_catLabel(c)), selected: category == c, onSelected: (_) => setState(() { category = c; tab = 1; })),
    ]),
    const SizedBox(height: 20),
    _heading(t('Featured collection', 'ప్రత్యేక కలెక్షన్')),
    const SizedBox(height: 8),
    ...catalog.take(4).map(_productRow),
    const SizedBox(height: 10),
    const Text('All products, prices and stock are fictional demo content.', style: TextStyle(color: Colors.black54, fontSize: 11)),
  ]);

  String _catLabel(String c) {
    if (!widget.telugu) return c;
    return {'All':'అన్నీ','Women':'మహిళలు','Men':'పురుషులు','Kids':'పిల్లలు','Accessories':'యాక్సెసరీస్'}[c]!;
  }

  Widget _shop() {
    final items = catalog.where((p) {
      final catMatch = category == 'All' || p.category == category;
      final q = query.toLowerCase();
      final queryMatch = p.name.toLowerCase().contains(q) || p.teName.contains(query);
      return catMatch && queryMatch;
    }).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: TextField(
          decoration: InputDecoration(
            hintText: t('Search fashion...', 'ఫ్యాషన్ వస్తువులు వెతకండి...'),
            prefixIcon: const Icon(Icons.search),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
          onChanged: (v) => setState(() => query = v),
        ),
      ),
      SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), child: Row(children: [
        for (final c in ['All','Women','Men','Kids','Accessories'])
          Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: ChoiceChip(label: Text(_catLabel(c)), selected: category == c, onSelected: (_) => setState(() => category = c))),
      ])),
      Expanded(child: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .72, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemBuilder: (_, i) => _productCard(items[i]),
      )),
    ]);
  }

  Widget _productCard(Product p) => TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 520),
    curve: Curves.easeOutBack,
    tween: Tween(begin: .94, end: 1),
    builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
    child: Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: InkWell(
          onTap: () => _showProduct(p),
          child: Container(width: double.infinity, color: const Color(0xFFF0E5D7), child: Stack(children: [
            Center(child: Hero(
              tag: 'product-${p.id}',
              child: Icon(p.icon, size: 58, color: maroon),
            )),
            Positioned(right: 4, top: 4, child: IconButton(
              onPressed: () => _toggleWish(p),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                child: Icon(
                  wishlist.contains(p.id) ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(wishlist.contains(p.id)),
                  color: maroon,
                ),
              ),
            )),
          ])),
        )),
        Padding(padding: const EdgeInsets.fromLTRB(9, 8, 9, 0), child: Text(widget.telugu ? p.teName : p.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
        Padding(padding: const EdgeInsets.fromLTRB(9, 2, 9, 6), child: Row(children: [
          Text('₹${p.price}', style: const TextStyle(color: maroon, fontWeight: FontWeight.bold)),
          const Spacer(),
          IconButton(visualDensity: VisualDensity.compact, onPressed: () => _addCart(p), icon: const Icon(Icons.add_shopping_cart, color: maroon)),
        ])),
      ]),
    ),
  );

  Widget _productRow(Product p) => Card(child: ListTile(
    leading: CircleAvatar(backgroundColor: gold.withOpacity(.2), child: Icon(p.icon, color: maroon)),
    title: Text(widget.telugu ? p.teName : p.name),
    subtitle: Text('₹${p.price} • Demo item'),
    trailing: IconButton(icon: const Icon(Icons.add_circle_outline, color: maroon), onPressed: () => _addCart(p)),
    onTap: () => _showProduct(p),
  ));

  void _showProduct(Product p) {
    int selectedSize = 1;
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: ivory,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 45, height: 5, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(5)))),
          const SizedBox(height: 16),
          Hero(
            tag: 'product-${p.id}',
            child: Container(height: 145, width: double.infinity, decoration: BoxDecoration(color: const Color(0xFFF0E5D7), borderRadius: BorderRadius.circular(18)), child: Icon(p.icon, size: 68, color: maroon)),
          ),
          const SizedBox(height: 12),
          Text(widget.telugu ? p.teName : p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text('₹${p.price}', style: const TextStyle(fontSize: 20, color: maroon, fontWeight: FontWeight.bold)),
          const SizedBox(height: 7),
          Text(p.description),
          const SizedBox(height: 12),
          Text(t('Choose size', 'సైజ్ ఎంచుకోండి'), style: const TextStyle(fontWeight: FontWeight.bold)),
          Wrap(spacing: 7, children: [for (int i=0; i<4; i++) ChoiceChip(label: Text(['S','M','L','XL'][i]), selected: selectedSize == i, onSelected: (_) => setSheet(() => selectedSize = i))]),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: maroon),
            onPressed: () { Navigator.pop(ctx); _addCart(p); },
            child: Text(t('Add to demo cart', 'డెమో కార్ట్‌లో చేర్చండి')),
          )),
          const SizedBox(height: 8),
        ]),
      )),
    );
  }

  void _toggleWish(Product p) {
    setState(() {
      if (!wishlist.add(p.id)) wishlist.remove(p.id);
    });
    _saveWishlist();
  }

  void _addCart(Product p) {
    setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1);
    _saveCart();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.telugu ? p.teName : p.name} ${t("added to demo cart", "డెమో కార్ట్‌లో చేర్చబడింది")}')));
  }

  Widget _wishlistPage() {
    final items = catalog.where((p) => wishlist.contains(p.id)).toList();
    if (items.isEmpty) return _empty(Icons.favorite_border, t('Your wishlist is empty', 'మీ విష్‌లిస్ట్ ఖాళీగా ఉంది'), t('Save products you like.', 'మీకు నచ్చిన వస్తువులను సేవ్ చేయండి.'));
    return ListView(padding: const EdgeInsets.all(12), children: items.map(_productRow).toList());
  }

  Widget _cartPage() {
    if (cart.isEmpty) return _empty(Icons.shopping_bag_outlined, t('Your demo cart is empty', 'మీ డెమో కార్ట్ ఖాళీగా ఉంది'), t('Explore the catalogue to add sample items.', 'నమూనా వస్తువులను చేర్చడానికి కలెక్షన్ చూడండి.'));
    return Column(children: [
      Expanded(child: ListView(padding: const EdgeInsets.all(12), children: cart.entries.map((e) {
        final p = catalog.firstWhere((x) => x.id == e.key);
        return Card(child: ListTile(
          leading: CircleAvatar(backgroundColor: gold.withOpacity(.2), child: Icon(p.icon, color: maroon)),
          title: Text(widget.telugu ? p.teName : p.name),
          subtitle: Text('₹${p.price} × ${e.value}'),
          trailing: Wrap(spacing: 0, children: [
            IconButton(onPressed: () {
              setState(() { if (e.value <= 1) { cart.remove(e.key); } else { cart[e.key] = e.value - 1; } });
              _saveCart();
            }, icon: const Icon(Icons.remove_circle_outline)),
            IconButton(onPressed: () {
              setState(() => cart.remove(e.key));
              _saveCart();
            }, icon: const Icon(Icons.delete_outline)),
          ]),
        ));
      }).toList())),
      Container(color: Colors.white, padding: const EdgeInsets.all(16), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(t('Demo subtotal', 'డెమో మొత్తం')), Text('₹$cartTotal', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
        const SizedBox(height: 8),
        const Text('No checkout, payment or real order is available in this demo.', style: TextStyle(fontSize: 11, color: Colors.black54)),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: FilledButton(
          onPressed: () => _notice(t('Demo only', 'డెమో మాత్రమే'), t('Checkout is intentionally disabled. No order or payment will be created.', 'చెకౌట్ నిలిపివేయబడింది. నిజమైన ఆర్డర్ లేదా చెల్లింపు సృష్టించబడదు.')),
          style: FilledButton.styleFrom(backgroundColor: maroon),
          child: Text(t('Checkout disabled', 'చెకౌట్ నిలిపివేయబడింది')),
        )),
      ])),
    ]);
  }

  Widget _profilePage() => ListView(padding: const EdgeInsets.all(16), children: [
    const CircleAvatar(radius: 38, backgroundColor: maroon, child: Icon(Icons.person, color: gold, size: 42)),
    const SizedBox(height: 10),
    Center(child: Text(t('Welcome to Dhanerams Fashions', 'ధనేరామ్స్ ఫ్యాషన్స్‌కు స్వాగతం'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
    const SizedBox(height: 6),
    const Center(child: Text('Private demo • No customer account required', style: TextStyle(fontSize: 11, color: Colors.black54))),
    const SizedBox(height: 18),
    _menu(Icons.storefront, t('Seller portal preview', 'సెల్లర్ పోర్టల్ ప్రివ్యూ'), () => _openInfo('Seller Portal Preview', 'Seller registration is simulated only. Live applications and document uploads are disabled in this demo.')),
    _menu(Icons.admin_panel_settings, t('Admin dashboard preview', 'అడ్మిన్ డాష్‌బోర్డ్ ప్రివ్యూ'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPreviewScreen()))),
    _menu(Icons.language, t('Change language', 'భాష మార్చండి'), () => widget.onLanguageChanged(!widget.telugu)),
    _menu(Icons.info_outline, t('About this demo', 'ఈ డెమో గురించి'), () => _openInfo('About Dhanerams Fashions', 'This is a non-commercial demonstration. All products, prices and seller data are illustrative.')),
    const SizedBox(height: 16),
    const Text('Dhanerams Fashions • Andhra Pradesh', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
  ]);

  Widget _menu(IconData icon, String label, VoidCallback action) => Card(child: ListTile(leading: Icon(icon, color: maroon), title: Text(label), trailing: const Icon(Icons.chevron_right), onTap: action));

  void _openInfo(String title, String body) => _notice(title, body);

  void _notice(String title, String body) => showDialog(context: context, builder: (_) => AlertDialog(
    title: Text(title),
    content: Text(body),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
  ));

  Widget _empty(IconData icon, String title, String subtitle) => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 60, color: gold),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
    ]),
  ));

  Widget _heading(String text) => Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: maroon));
}

class AdminPreviewScreen extends StatelessWidget {
  const AdminPreviewScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Admin Dashboard Preview')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: maroon, borderRadius: BorderRadius.circular(18)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('DHANERAMS FASHIONS', style: TextStyle(color: gold, fontWeight: FontWeight.bold, letterSpacing: 1)),
        SizedBox(height: 6),
        Text('Demo administrator overview', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 5),
        Text('Illustrative numbers only – no live business data.', style: TextStyle(color: Colors.white70, fontSize: 11)),
      ])),
      const SizedBox(height: 14),
      const Wrap(spacing: 10, runSpacing: 10, children: [
        _Metric(label: 'Demo products', value: '08', icon: Icons.inventory_2),
        _Metric(label: 'Demo sellers', value: '03', icon: Icons.store),
        _Metric(label: 'Pending review', value: '02', icon: Icons.pending_actions),
        _Metric(label: 'Demo orders', value: '00', icon: Icons.receipt_long),
      ]),
      const SizedBox(height: 18),
      const Text('Seller applications – sample data', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: maroon)),
      const Card(child: ListTile(leading: CircleAvatar(child: Icon(Icons.store)), title: Text('Sree Lakshmi Boutique'), subtitle: Text('Demo status: Pending review'), trailing: Chip(label: Text('DEMO')))),
      const Card(child: ListTile(leading: CircleAvatar(child: Icon(Icons.store)), title: Text('Vijaya Fashion House'), subtitle: Text('Demo status: Approved'), trailing: Chip(label: Text('DEMO')))),
      const SizedBox(height: 12),
      const Text('Admin actions are not connected. No seller can be approved or rejected from this preview.', style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  );
}

class _Metric extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _Metric({required this.label, required this.value, required this.icon});
  @override
  Widget build(BuildContext context) => SizedBox(width: 155, child: Card(child: Padding(
    padding: const EdgeInsets.all(14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: maroon),
      const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: maroon)),
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    ]),
  )));
}
