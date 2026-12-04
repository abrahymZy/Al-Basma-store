import 'package:flutter/material.dart';
import '../../state/admin_state.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  final AdminState state;

  const AdminAnalyticsScreen({super.key, required this.state});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  int? _selectedDayIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final secondaryColor = theme.colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إحصائيات المبيعات والرسوم البيانية'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListenableBuilder(
          listenable: widget.state,
          builder: (context, child) {
            final orders = widget.state.orders;
            final products = widget.state.products;

            // Filter delivered orders
            final deliveredOrders = orders.where((o) => o['status'] == 'تم التوصيل').toList();

            // Total revenue from delivered orders
            final totalDeliveredRevenue = deliveredOrders.fold<double>(
              0.0,
              (sum, o) => sum + ((o['total_amount'] as num?)?.toDouble() ?? 0.0),
            );

            // Average delivered order value
            final avgDeliveredValue = deliveredOrders.isNotEmpty
                ? totalDeliveredRevenue / deliveredOrders.length
                : 0.0;

            // 1. Group daily delivered orders sales for current month
            final now = DateTime.now();
            final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
            final Map<int, double> dailyRevenue = {for (int i = 1; i <= daysInMonth; i++) i: 0.0};
            final Map<int, int> dailyOrderCount = {for (int i = 1; i <= daysInMonth; i++) i: 0};

            for (var order in deliveredOrders) {
              if (order['date'] != null) {
                final dt = DateTime.tryParse(order['date'].toString())?.toLocal();
                if (dt != null && dt.year == now.year && dt.month == now.month) {
                  final day = dt.day;
                  final amount = (order['total_amount'] as num?)?.toDouble() ?? 0.0;
                  dailyRevenue[day] = (dailyRevenue[day] ?? 0.0) + amount;
                  dailyOrderCount[day] = (dailyOrderCount[day] ?? 0) + 1;
                }
              }
            }

            // Find peak daily revenue
            double maxDailyRevenue = 0.0;
            dailyRevenue.forEach((day, rev) {
              if (rev > maxDailyRevenue) maxDailyRevenue = rev;
            });
            if (maxDailyRevenue == 0) maxDailyRevenue = 100.0; // avoid div by zero

            // 2. Top selling products
            final topProducts = List<Map<String, dynamic>>.from(products);
            topProducts.sort((a, b) {
              final aSold = (a['total_sold'] as num?)?.toInt() ?? 0;
              final bSold = (b['total_sold'] as num?)?.toInt() ?? 0;
              return bSold.compareTo(aSold);
            });

            final maxSold = topProducts.isNotEmpty
                ? ((topProducts.first['total_sold'] as num?)?.toInt() ?? 1)
                : 1;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month Header Tag
                  Row(
                    children: [
                      Icon(Icons.calendar_month_rounded, color: primaryColor, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'تقرير شهر ${now.month} / ${now.year}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // KPI Summary Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.5,
                    children: [
                      _kpiCard(
                        'إجمالي المبيعات الموصلة',
                        '${totalDeliveredRevenue.toStringAsFixed(2)} ريال',
                        Icons.payments_rounded,
                        secondaryColor,
                      ),
                      _kpiCard(
                        'الطلبات الموصلة',
                        '${deliveredOrders.length} طلب',
                        Icons.local_shipping_rounded,
                        primaryColor,
                      ),
                      _kpiCard(
                        'إجمالي عدد الطلبات',
                        '${orders.length} طلب',
                        Icons.receipt_long_rounded,
                        Colors.blue,
                      ),
                      _kpiCard(
                        'متوسط قيمة الطلب',
                        '${avgDeliveredValue.toStringAsFixed(2)} ريال',
                        Icons.analytics_rounded,
                        Colors.teal,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // CHART 1: Daily Revenue of Delivered Orders per Day of Month
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(Icons.bar_chart_rounded, color: primaryColor, size: 22),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'إجمالي مبيعات الطلبات الموصلة (يومياً)',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'المبيعات المكتملة في كل يوم من أيام الشهر الحالي (1 إلى $daysInMonth)',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 20),

                          // Selected Day Tooltip Banner
                          if (_selectedDayIndex != null && dailyRevenue.containsKey(_selectedDayIndex))
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'اليوم $_selectedDayIndex في الشهر:',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '${dailyRevenue[_selectedDayIndex]?.toStringAsFixed(2)} ريال (${dailyOrderCount[_selectedDayIndex]} طلبات موصلة)',
                                    style: TextStyle(
                                      color: primaryColor,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Interactive Custom Daily Bar Chart
                          SizedBox(
                            height: 180,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: daysInMonth,
                              itemBuilder: (ctx, index) {
                                final dayNum = index + 1;
                                final rev = dailyRevenue[dayNum] ?? 0.0;
                                final heightPct = (rev / maxDailyRevenue).clamp(0.05, 1.0);
                                final isSelected = _selectedDayIndex == dayNum;

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedDayIndex = dayNum;
                                    });
                                  },
                                  child: Container(
                                    width: 32,
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        // Revenue label if > 0
                                        if (rev > 0)
                                          FittedBox(
                                            child: Text(
                                              '${rev.toInt()}',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: primaryColor,
                                              ),
                                            ),
                                          ),
                                        const SizedBox(height: 4),
                                        // Bar representation
                                        FractionallySizedBox(
                                          heightFactor: heightPct,
                                          child: AnimatedContainer(
                                            duration: const Duration(milliseconds: 300),
                                            width: 18,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.bottomCenter,
                                                end: Alignment.topCenter,
                                                colors: isSelected
                                                    ? [secondaryColor, primaryColor]
                                                    : rev > 0
                                                        ? [primaryColor.withValues(alpha: 0.5), primaryColor]
                                                        : [Colors.grey.shade300, Colors.grey.shade400],
                                              ),
                                              borderRadius: BorderRadius.circular(6),
                                              boxShadow: isSelected
                                                  ? [
                                                      BoxShadow(
                                                        color: secondaryColor.withValues(alpha: 0.4),
                                                        blurRadius: 8,
                                                      )
                                                    ]
                                                  : null,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        // Day Number
                                        Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: isSelected
                                              ? BoxDecoration(
                                                  color: primaryColor,
                                                  shape: BoxShape.circle,
                                                )
                                              : null,
                                          child: Text(
                                            '$dayNum',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                              color: isSelected ? Colors.white : Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // CHART 2: Top Selling Products
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: secondaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(Icons.local_fire_department_rounded, color: secondaryColor, size: 22),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'أكثر الطلبات والمنتجات مبيعاً',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'ترتيب المنتجات تنازلياً حسب إجمالي كمية المبيعات',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 20),

                          if (topProducts.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.0),
                                child: Text('لا توجد بيانات منتجات حالياً.'),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: topProducts.length > 5 ? 5 : topProducts.length,
                              itemBuilder: (ctx, i) {
                                final prod = topProducts[i];
                                final sold = (prod['total_sold'] as num?)?.toInt() ?? 0;
                                final pct = maxSold > 0 ? (sold / maxSold).clamp(0.05, 1.0) : 0.05;

                                final hasImg = prod['image'] != null && prod['image'].toString().startsWith('http');

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          // Rank Badge
                                          Container(
                                            width: 24,
                                            height: 24,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: i == 0
                                                  ? Colors.amber
                                                  : (i == 1
                                                      ? Colors.grey.shade400
                                                      : (i == 2 ? Colors.brown.shade300 : primaryColor.withValues(alpha: 0.15))),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Text(
                                              '${i + 1}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: i < 3 ? Colors.white : primaryColor,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),

                                          // Thumbnail
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Container(
                                              width: 38,
                                              height: 38,
                                              color: primaryColor.withValues(alpha: 0.08),
                                              child: hasImg
                                                  ? Image.network(prod['image'], fit: BoxFit.cover)
                                                  : Icon(Icons.shopping_bag_rounded, size: 20, color: primaryColor),
                                            ),
                                          ),
                                          const SizedBox(width: 10),

                                          // Product Name
                                          Expanded(
                                            child: Text(
                                              prod['name'] ?? '',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),

                                          // Sold Badge
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: secondaryColor.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              '$sold مبيعات',
                                              style: TextStyle(
                                                color: secondaryColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),

                                      // Sales Volume Bar
                                      LayoutBuilder(
                                        builder: (ctx, constraints) {
                                          return Stack(
                                            children: [
                                              Container(
                                                height: 10,
                                                width: constraints.maxWidth,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  borderRadius: BorderRadius.circular(5),
                                                ),
                                              ),
                                              AnimatedContainer(
                                                duration: const Duration(milliseconds: 400),
                                                height: 10,
                                                width: constraints.maxWidth * pct,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [primaryColor, secondaryColor],
                                                  ),
                                                  borderRadius: BorderRadius.circular(5),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
