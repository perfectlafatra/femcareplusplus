// femcare_plus/lib/utils/scroll_utils.dart
import 'package:flutter/material.dart';

/// 🎯 UTILITAIRES DE SCROLLING PROFESSIONNEL
/// Fournit des wrappers de scrolling réutilisables pour toutes les pages

class ScrollUtils {
  /// 📱 SCROLLVIEW PROFESSIONNEL AVEC REFRESH INDICATOR
  static Widget buildProfessionalScrollView({
    required BuildContext context,
    required List<Widget> children,
    VoidCallback? onRefresh,
    ScrollController? controller,
    bool showScrollToTop = true,
    String? emptyMessage,
    bool isEmpty = false,
  }) {
    final scrollView = CustomScrollView(
      controller: controller,
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        if (!isEmpty)
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) => children[index],
              childCount: children.length,
            ),
          )
        else
          SliverFillRemaining(
            child: _buildEmptyState(context, emptyMessage),
          ),
      ],
    );

    if (onRefresh != null) {
      return RefreshIndicator(
        onRefresh: () async => onRefresh(),
        child: scrollView,
      );
    }

    return scrollView;
  }

  /// 📋 SCROLLVIEW SIMPLE POUR CONTENU STRUCTURÉ
  static Widget buildStructuredScrollView({
    required List<Widget> sections,
    EdgeInsets padding = const EdgeInsets.all(16.0),
    ScrollController? controller,
  }) {
    return SingleChildScrollView(
      controller: controller,
      physics: const BouncingScrollPhysics(),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < sections.length; i++) ...[
            sections[i],
            if (i < sections.length - 1) const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  /// 🎪 SCROLLVIEW AVEC SECTIONS ANIMÉES
  static Widget buildAnimatedScrollView({
    required List<Widget> sections,
    ScrollController? controller,
  }) {
    return CustomScrollView(
      controller: controller,
      physics: const BouncingScrollPhysics(),
      slivers: [
        for (final section in sections)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: section,
            ),
          ),
      ],
    );
  }

  /// 📊 SCROLLVIEW POUR TABLEAUX/DONNÉES
  static Widget buildDataScrollView({
    required List<Widget> headers,
    required List<Widget> dataRows,
    ScrollController? controller,
  }) {
    return CustomScrollView(
      controller: controller,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _StickyHeaderDelegate(
            child: Container(
              color: Colors.white,
              child: Row(
                children: headers,
              ),
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
                (context, index) => dataRows[index],
            childCount: dataRows.length,
          ),
        ),
      ],
    );
  }

  /// 🎯 CONTAINER DE SECTION AVEC STYLE COHÉRENT
  static Widget buildSectionContainer({
    required Widget child,
    EdgeInsets margin = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    EdgeInsets padding = const EdgeInsets.all(16.0),
    Color backgroundColor = Colors.white,
    double borderRadius = 12.0,
    bool withShadow = true,
  }) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: withShadow
            ? [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ]
            : null,
        border: Border.all(
          color: Colors.grey.withAlpha(50),
          width: 1,
        ),
      ),
      child: child,
    );
  }

  /// 📝 CONTAINER DE CARTE AVEC ANIMATION
  static Widget buildAnimatedCard({
    required Widget child,
    VoidCallback? onTap,
    EdgeInsets margin = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    Color backgroundColor = Colors.white,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: child,
        ),
      ),
    );
  }

  /// 🌀 ÉTAT VIDE STYLISÉ
  static Widget _buildEmptyState(BuildContext context, String? message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withAlpha(100),
          ),
          const SizedBox(height: 16),
          Text(
            message ?? 'Aucune donnée disponible',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// 🎪 DELEGATE POUR EN-TÊTES FIXES
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyHeaderDelegate({required this.child});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 50;

  @override
  double get minExtent => 50;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}

/// 🎯 WRAPPER DE PAGE COMPLÈTE AVEC SCROLLING
class ScrollablePage extends StatelessWidget {
  final Widget child;
  final bool withRefresh;
  final VoidCallback? onRefresh;
  final ScrollController? controller;
  final EdgeInsets padding;

  const ScrollablePage({
    super.key,
    required this.child,
    this.withRefresh = false,
    this.onRefresh,
    this.controller,
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding,
      child: child,
    );

    if (withRefresh && onRefresh != null) {
      return RefreshIndicator(
        onRefresh: () async => onRefresh!(),
        child: SingleChildScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          child: content,
        ),
      );
    }

    return SingleChildScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      child: content,
    );
  }
}

/// 📱 TEMPLATE DE PAGE AVEC SCROLLING PROFESSIONNEL
class ProfessionalScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool withRefresh;
  final VoidCallback? onRefresh;
  final Color? backgroundColor;

  const ProfessionalScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.withRefresh = false,
    this.onRefresh,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? Colors.grey[50],
      appBar: AppBar(
        title: Text(title),
        actions: actions,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: withRefresh
          ? RefreshIndicator(
        onRefresh: () async => onRefresh?.call(),
        child: _buildBody(),
      )
          : _buildBody(),
      floatingActionButton: floatingActionButton,
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: body,
    );
  }
}