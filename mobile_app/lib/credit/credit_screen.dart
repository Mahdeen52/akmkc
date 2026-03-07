import 'package:flutter/material.dart';
import 'dart:ui';
import '../services/credit_service.dart';

class CreditScreen extends StatefulWidget {
  const CreditScreen({super.key});

  @override
  State<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends State<CreditScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isLogoHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
        
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Golden Theme colors
    final goldColor = const Color(0xFFD4AF37); // Classic Gold
    final offWhite = isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF9F9F9);
    final cardColor = isDark ? const Color(0xFF2D2D2D) : Colors.white;

    return Scaffold(
      backgroundColor: offWhite,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Credit status',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        leadingWidth: 120,
        leading: Center(
          child: MouseRegion(
            onEnter: (_) => setState(() => _isLogoHovered = true),
            onExit: (_) => setState(() => _isLogoHovered = false),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/products'),
              child: AnimatedScale(
                scale: _isLogoHovered ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Text(
                    'YouNeed',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: goldColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea( 
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. Main Credit Card (Split: Progress Left, Badge Right)
                    ValueListenableBuilder<int>(
                      valueListenable: CreditService().creditScoreNotifier,
                      builder: (context, score, child) {
                        return _buildMainCreditCard(context, score, goldColor, cardColor, isDark);
                      },
                    ),
                    
                    const SizedBox(height: 40),
                    
                    Text(
                      'Account Statistics',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // 3. Stats Row (Side by Side)
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Active',
                            value: ValueListenableBuilder<int>(
                              valueListenable: CreditService().activeLoanCountNotifier,
                              builder: (context, count, _) => Text(
                                '$count/2',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: count >= 2 ? Colors.redAccent : goldColor,
                                ),
                              ),
                            ),
                            desc: 'Loans in use',
                            icon: Icons.swap_horiz,
                            gold: goldColor,
                            color: cardColor,
                            isDark: isDark,
                            warning: CreditService().activeLoanCountNotifier.value >= 2 ? 'LIMIT REACHED' : null,
                            detailMessage: 'Your active loan count. You can have up to 2 active loans at a time. Complete current payments to increase your limit and score.',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: StatCard(
                            title: 'Reward',
                            value: Text(
                              '${(CreditService().getDiscount() * 100).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: goldColor,
                              ),
                            ),
                            desc: 'Current discount',
                            icon: Icons.card_giftcard,
                            gold: goldColor,
                            color: cardColor,
                            isDark: isDark,
                            detailMessage: 'Your current loyalty discount. This percentage is deducted from the service fees of every future purchase. Higher tiers unlock up to 20% discount.',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: StatCard(
                            title: 'History',
                            value: const Text(
                              'Steady',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.greenAccent,
                              ),
                            ),
                            desc: 'Score trend',
                            icon: Icons.trending_up,
                            gold: goldColor,
                            color: cardColor,
                            isDark: isDark,
                            detailMessage: 'Your payment consistency. A \'Steady\' history indicates timely payments, which is the fastest way to reach the Platinum tier.',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: StatCard(
                            title: 'Next',
                            value: Builder(
                              builder: (context) {
                                  final next = CreditService().getNextTierInfo();
                                  return Text(
                                    next['label'],
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      color: goldColor.withOpacity(0.8),
                                    ),
                                  );
                               }
                            ),
                            desc: 'Upcoming tier',
                            icon: Icons.lock_open,
                            gold: goldColor,
                            color: cardColor,
                            isDark: isDark,
                            detailMessage: 'Your progress towards the next credit tier. Higher tiers offer better loan terms, higher limits, and greater rewards.',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainCreditCard(BuildContext context, int score, Color gold, Color cardBg, bool isDark) {
    final tier = CreditService().getTier();
    final nextInfo = CreditService().getNextTierInfo();
    final double progress = nextInfo['max'] ? 1.0 : (score / nextInfo['threshold']);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: gold.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          // Left Side: Progress & Score
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Credit Score',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.black54,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  score.toString(),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 16),
                // Progress Bar
                Container(
                  height: 6,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress,
                    child: Container(
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(3),
                        boxShadow: [
                          BoxShadow(color: gold.withOpacity(0.3), blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Next: ${nextInfo['label']}',
                  style: TextStyle(
                    color: gold.withOpacity(0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 20),
          
          // Right Side: Tier Badge
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getTierIcon(tier),
                    color: gold,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tier,
                  style: TextStyle(
                    color: gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'TIER ACTIVE',
                  style: TextStyle(
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTierIcon(String tier) {
    switch (tier) {
      case 'Platinum': return Icons.diamond;
      case 'Gold': return Icons.star_rounded;
      case 'Silver': return Icons.workspace_premium;
      default: return Icons.military_tech;
    }
  }

}

class StatCard extends StatefulWidget {
  final String title;
  final Widget value;
  final String desc;
  final IconData icon;
  final Color gold;
  final Color color;
  final bool isDark;
  final String? warning;
  final String detailMessage;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.desc,
    required this.icon,
    required this.gold,
    required this.color,
    required this.isDark,
    required this.detailMessage,
    this.warning,
  });

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  bool _isHovered = false;

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: widget.gold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 32),
            Icon(widget.icon, color: widget.gold, size: 48),
            const SizedBox(height: 16),
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: widget.isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.detailMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: widget.isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.gold,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'GOT IT',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => _showDetail(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()..translate(0.0, _isHovered ? -8.0 : 0.0),
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 8),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.gold.withOpacity(_isHovered ? 0.3 : 0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(widget.isDark ? 0.2 : 0.05),
                blurRadius: _isHovered ? 20 : 10,
                offset: Offset(0, _isHovered ? 8 : 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: widget.gold.withOpacity(0.6), size: 24),
              const SizedBox(height: 16),
              widget.value,
              if (widget.warning != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.warning!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    color: Colors.redAccent,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                widget.desc,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.gold.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: widget.isDark ? Colors.white : Colors.black87,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
