import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Core/appData.dart';
import '../../../Core/responsive.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/catalog_models.dart';
import '../../../Data/models/auction_models.dart';
import '../Product/ProductDetailsScreen.dart';
import '../Auction/auction_detail_screen.dart';
import 'cart_controller.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CustomerApi _customerApi = CustomerApi();
  late final CartController _cartController;

  bool _isLoading = true;
  String? _error;
  List<Product> _products = const [];
  List<Auction> _auctions = const [];

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<CartController>()) {
      Get.put(CartController(), permanent: true);
    }
    _cartController = Get.find<CartController>();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      // Load both products and auctions in parallel
      final productFuture = _customerApi.fetchProducts();
      final auctionFuture = _customerApi.fetchAuctions();

      final results = await Future.wait([productFuture, auctionFuture]);

      if (!mounted) return;
      setState(() {
        _products = (results[0] as ProductListResponse).products;
        _auctions = (results[1] as AuctionListResponse).auctions;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'ডাটা লোড করা যায়নি';
      });
    }
  }

  Future<void> _onRefresh() async {
    await _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Container(
      color: backgroundColor,
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? _buildErrorState()
                : _buildContent(),
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: Get.height * 0.3),
        Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(
              _error ?? '',
              style: const TextStyle(fontSize: 14, color: Colors.black),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: _loadProducts,
              child: const Text("পুনরায় চেষ্টা করুন"),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContent() {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: Responsive.mediumSpacing),
      children: [
        // আজকের বাজার মূল্য (Today's Market Price)
        _buildSectionTitle("আজকের বাজার মূল্য"),
        SizedBox(height: Responsive.smallSpacing),
        _buildMarketPriceSection(),

        SizedBox(height: Responsive.largeSpacing),

        // চলতি বিডিং (Current Bidding)
        _buildSectionTitle("চলতি বিডিং"),
        SizedBox(height: Responsive.smallSpacing),
        _buildBiddingSection(),

        SizedBox(height: Responsive.largeSpacing),

        // আজকের অফার (Today's Offer) - Static Banner
        _buildSectionTitle("আজকের অফার"),
        SizedBox(height: Responsive.smallSpacing),
        _buildOfferBanner(),

        SizedBox(height: Responsive.largeSpacing),

        // পণ্যসমূহ (Products)
        _buildSectionTitle("পণ্যসমূহ"),
        SizedBox(height: Responsive.smallSpacing),
        _buildProductsSection(),

        SizedBox(height: Responsive.largeSpacing),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Responsive.mediumSpacing),
      child: Text(
        title,
        style: TextStyle(
          fontSize: Responsive.headingFontSize,
          fontWeight: FontWeight.bold,
          color: fontColor,
        ),
      ),
    );
  }

  Widget _buildMarketPriceSection() {
    // Show first 8 products for continuous scrolling
    final marketProducts = _products.take(8).toList();

    if (marketProducts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            "কোন পণ্য পাওয়া যায়নি",
            style: TextStyle(color: fontColor),
          ),
        ),
      );
    }

    return SizedBox(
      height: 80,
      child: _AutoScrollingMarketPrices(products: marketProducts),
    );
  }

  Widget _buildBiddingSection() {
    // Show active auctions for bidding
    final activeAuctions = _auctions
        .where((auction) {
          // Show only active or pending auctions
          return auction.statusRaw == '1' ||
              auction.statusRaw == '2' ||
              auction.statusRaw == 'pending' ||
              auction.statusRaw == 'active';
        })
        .take(6)
        .toList();

    if (activeAuctions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            "কোন চলতি বিডিং পাওয়া যায়নি",
            style: TextStyle(color: fontColor),
          ),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: activeAuctions.length,
        itemBuilder: (context, index) {
          final auction = activeAuctions[index];
          return _buildBiddingCard(auction);
        },
      ),
    );
  }

  Widget _buildBiddingCard(Auction auction) {
    return GestureDetector(
      onTap: () {
        // Navigate to auction detail screen for bidding
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AuctionDetailScreen(auctionId: auction.id),
          ),
        );
      },
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: primaryColor.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getAuctionStatusColor(auction.statusRaw),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                auction.status,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Product Name
            Text(
              auction.productName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: fontColor,
              ),
            ),
            const SizedBox(height: 8),
            // Auction Info
            Row(
              children: [
                Icon(Icons.inventory_2_outlined,
                    size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    "${auction.quantity} ${auction.unit}",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.price_check, size: 14, color: primaryColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    "৳${auction.minimumBidPrice}/${auction.unit}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.people, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  "${auction.totalBidders} বিডার",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Deadline
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time, size: 12, color: Colors.red.shade700),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _formatDeadline(auction.deadline),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getAuctionStatusColor(String statusRaw) {
    final normalized = statusRaw.trim().toLowerCase();
    if (normalized == '1' || normalized == 'pending') {
      return Colors.orange;
    } else if (normalized == '2' || normalized == 'active') {
      return Colors.green;
    } else if (normalized == '3' || normalized == 'completed') {
      return Colors.blue;
    } else {
      return Colors.grey;
    }
  }

  String _formatDeadline(String deadline) {
    if (deadline.isEmpty) return "শীঘ্রই শেষ";

    try {
      // Parse date string like "31/12/2025 03:15 AM"
      final parts = deadline.split(' ');
      if (parts.length < 2) return deadline;

      final datePart = parts[0]; // "31/12/2025"
      final timePart = parts[1]; // "03:15"
      final amPm = parts.length > 2 ? parts[2] : '';

      final dateParts = datePart.split('/');
      if (dateParts.length != 3) return deadline;

      final timeParts = timePart.split(':');
      if (timeParts.length != 2) return deadline;

      int hour = int.tryParse(timeParts[0]) ?? 0;
      int minute = int.tryParse(timeParts[1]) ?? 0;

      if (amPm.toUpperCase() == 'PM' && hour != 12) hour += 12;
      if (amPm.toUpperCase() == 'AM' && hour == 12) hour = 0;

      final deadlineDate = DateTime(
        int.tryParse(dateParts[2]) ?? DateTime.now().year,
        int.tryParse(dateParts[1]) ?? DateTime.now().month,
        int.tryParse(dateParts[0]) ?? DateTime.now().day,
        hour,
        minute,
      );

      final now = DateTime.now();
      final difference = deadlineDate.difference(now);

      if (difference.isNegative) return "শেষ হয়েছে";

      final hours = difference.inHours;
      final days = difference.inDays;

      if (days > 0) {
        return "$days দিন বাকি";
      } else if (hours > 0) {
        return "$hours ঘন্টা বাকি";
      } else {
        final minutes = difference.inMinutes;
        return "$minutes মিনিট বাকি";
      }
    } catch (e) {
      return deadline;
    }
  }

  Widget _buildOfferBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            Color(0xff6BA5E7),
            Color(0xff8BB8F0),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 20,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "২০০০ টাকার পণ্য কিনলে",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Color(0xff88BB40),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "২০০ টাকা ক্যাশব্যাক",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            top: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: Image.asset(
                'assets/samplecrop.jpg',
                height: 140,
                width: 140,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 140,
                  color: Color(0xff8BB8F0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsSection() {
    if (_products.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(Responsive.mediumSpacing),
        child: Center(
          child: Text(
            "কোন পণ্য পাওয়া যায়নি",
            style:
                TextStyle(color: fontColor, fontSize: Responsive.bodyFontSize),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: Responsive.mediumSpacing),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.gridColumns,
        mainAxisSpacing: Responsive.smallSpacing,
        crossAxisSpacing: Responsive.smallSpacing,
        childAspectRatio: Responsive.isMobile ? 0.68 : 0.75,
      ),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return _buildProductCard(product);
      },
    );
  }

  Widget _buildProductCard(Product product) {
    return GestureDetector(
      onTap: () {
        Get.to(() => ProductDetailsScreen(product: product));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Responsive.cardBorderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Container(
                  height: Responsive.productImageHeight,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(Responsive.cardBorderRadius),
                      topRight: Radius.circular(Responsive.cardBorderRadius),
                    ),
                  ),
                  child: product.imageUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.only(
                            topLeft:
                                Radius.circular(Responsive.cardBorderRadius),
                            topRight:
                                Radius.circular(Responsive.cardBorderRadius),
                          ),
                          child: Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildDemoIcon(),
                          ),
                        )
                      : _buildDemoIcon(),
                ),

                // Product Details
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(Responsive.cardPadding * 0.7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Name
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.bodyFontSize * 0.95,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: Responsive.hp(0.3)),

                        // Unit info
                        Text(
                          "প্রতি ${_formatUnitLabel(product)}",
                          style: TextStyle(
                            fontSize: Responsive.smallFontSize * 0.9,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: Responsive.hp(0.4)),

                        // Price - Large and green
                        Text(
                          "৳${product.price}",
                          style: TextStyle(
                            fontSize: Responsive.headingFontSize * 0.95,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        SizedBox(height: Responsive.hp(0.3)),

                        // Min Order
                        Text(
                          "ন্যূনতম ${product.minOrder.isNotEmpty ? product.minOrder : '1'} ${_formatUnitLabel(product)}",
                          style: TextStyle(
                            fontSize: Responsive.captionFontSize * 0.85,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),

                        // Add to Cart Button
                        Get.isRegistered<CartController>()
                            ? GetBuilder<CartController>(
                                builder: (controller) {
                                  final quantity =
                                      controller.quantityFor(product.id);
                                  return quantity == 0
                                      ? _buildAddButton(product)
                                      : _buildQuantityStepper(
                                          product, quantity);
                                },
                              )
                            : _buildAddButton(product),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAddButton(Product product) {
    return SizedBox(
      width: double.infinity,
      height: Responsive.smallButtonHeight * 0.9,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(Responsive.cardBorderRadius * 0.75),
          ),
        ),
        onPressed: () => _cartController.addProduct(product),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: Responsive.smallIconSize * 0.9),
            SizedBox(width: Responsive.wp(0.8)),
            Flexible(
              child: Text(
                'কার্টে যোগ করুন',
                style: TextStyle(
                  fontSize: Responsive.captionFontSize * 0.9,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityStepper(Product product, int quantity) {
    return Container(
      height: Responsive.smallButtonHeight * 0.9,
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(Responsive.cardBorderRadius * 0.75),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.remove, size: Responsive.smallIconSize * 0.9),
            color: Colors.white,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(
              minWidth: Responsive.smallButtonHeight * 0.9,
              minHeight: Responsive.smallButtonHeight * 0.9,
            ),
            onPressed: () => _cartController.decrement(product.id),
          ),
          Text(
            quantity.toString(),
            style: TextStyle(
              fontSize: Responsive.bodyFontSize * 0.9,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          IconButton(
            icon: Icon(Icons.add, size: Responsive.smallIconSize * 0.9),
            color: Colors.white,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(
              minWidth: Responsive.smallButtonHeight * 0.9,
              minHeight: Responsive.smallButtonHeight * 0.9,
            ),
            onPressed: () => _cartController.increment(product.id),
          ),
        ],
      ),
    );
  }

  String _formatUnitLabel(Product product) {
    if (product.unitLabel.isNotEmpty) {
      return product.unitLabel;
    }
    if (product.unit.isNotEmpty) {
      return product.unit;
    }
    return 'কেজি';
  }

  Widget _buildDemoIcon() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_basket,
            size: Responsive.largeIconSize * 1.5,
            color: primaryColor.withValues(alpha: 0.4),
          ),
          SizedBox(height: Responsive.hp(0.5)),
          Text(
            'পণ্য',
            style: TextStyle(
              fontSize: Responsive.captionFontSize,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// Auto-scrolling widget for market prices (like news ticker)
class _AutoScrollingMarketPrices extends StatefulWidget {
  final List<Product> products;

  const _AutoScrollingMarketPrices({required this.products});

  @override
  State<_AutoScrollingMarketPrices> createState() =>
      _AutoScrollingMarketPricesState();
}

class _AutoScrollingMarketPricesState
    extends State<_AutoScrollingMarketPrices> {
  late ScrollController _scrollController;
  late List<Product> _infiniteProducts;
  bool _isUserScrolling = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    // Duplicate products for infinite scroll effect
    _infiniteProducts = [
      ...widget.products,
      ...widget.products,
      ...widget.products
    ];
    _scrollController.addListener(_onScroll);
    _startAutoScroll();
  }

  void _onScroll() {
    // This listener is kept for future use if needed
  }

  void _startAutoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients || _isUserScrolling) return;

      final maxScroll = _scrollController.position.maxScrollExtent;
      final duration = Duration(seconds: _infiniteProducts.length * 3);

      _scrollController
          .animateTo(
        maxScroll,
        duration: duration,
        curve: Curves.linear,
      )
          .then((_) {
        if (!mounted) return;
        _scrollController.jumpTo(0);
        Future.delayed(Duration(milliseconds: 500), () {
          if (mounted) _startAutoScroll();
        });
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanDown: (_) => setState(() => _isUserScrolling = true),
      onPanEnd: (_) {
        Future.delayed(Duration(seconds: 3), () {
          if (mounted) {
            setState(() => _isUserScrolling = false);
            _startAutoScroll();
          }
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
        ),
        child: ListView.builder(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: _infiniteProducts.length,
          itemBuilder: (context, index) {
            final product = _infiniteProducts[index];
            return _MarketPriceTicker(product: product);
          },
        ),
      ),
    );
  }
}

class _MarketPriceTicker extends StatelessWidget {
  final Product product;

  const _MarketPriceTicker({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Product Name
          Text(
            product.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: fontColor,
            ),
          ),
          const SizedBox(width: 12),
          // Price
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              "৳${product.price}/${_formatUnitLabel(product)}",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Arrow indicator
          Icon(
            Icons.arrow_upward,
            size: 16,
            color: primaryColor,
          ),
        ],
      ),
    );
  }

  String _formatUnitLabel(Product product) {
    if (product.unitLabel.isNotEmpty) {
      return product.unitLabel;
    }
    if (product.unit.isNotEmpty) {
      return product.unit;
    }
    return 'কেজি';
  }
}
