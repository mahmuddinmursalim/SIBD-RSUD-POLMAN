import 'package:material_ui/material_ui.dart';

import '../core/data_store.dart';
import '../core/navigation.dart';
import '../core/theme.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';
import '../widgets/footer.dart';
import '../widgets/navbar.dart';
import 'dashboard_page.dart';
import 'donors_page.dart';
import 'requests_page.dart';
import 'search_page.dart';
import 'stock_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final ScrollController _scrollController = ScrollController();

  AppPage _page = AppPage.dashboard;
  String _searchQuery = '';
  String _stockFilter = '';
  String _donorFilter = '';
  String _requestFilter = '';

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _go(AppPage page, {String query = ''}) {
    setState(() {
      _page = page;
      switch (page) {
        case AppPage.dashboard:
          break;
        case AppPage.stock:
          _stockFilter = query;
          break;
        case AppPage.donors:
          _donorFilter = query;
          break;
        case AppPage.requests:
          _requestFilter = query;
          break;
        case AppPage.search:
          _searchQuery = query;
          break;
      }
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _openHit(SearchHit hit) {
    switch (hit.category) {
      case SearchCategory.stok:
        _go(AppPage.stock, query: hit.filter);
        break;
      case SearchCategory.pendonor:
        _go(AppPage.donors, query: hit.filter);
        break;
      case SearchCategory.permintaan:
        _go(AppPage.requests, query: hit.filter);
        break;
      case SearchCategory.informasi:
        break;
    }
  }

  Widget _buildPage() {
    switch (_page) {
      case AppPage.dashboard:
        return DashboardPage(onNavigate: _go);
      case AppPage.stock:
        return StockPage(
          key: ValueKey('stock-$_stockFilter'),
          initialQuery: _stockFilter,
        );
      case AppPage.donors:
        return DonorsPage(
          key: ValueKey('donors-$_donorFilter'),
          initialQuery: _donorFilter,
        );
      case AppPage.requests:
        return RequestsPage(
          key: ValueKey('requests-$_requestFilter'),
          initialQuery: _requestFilter,
        );
      case AppPage.search:
        return SearchPage(
          key: ValueKey('search-$_searchQuery'),
          initialQuery: _searchQuery,
          onOpenHit: _openHit,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      bottomNavigationBar: AppBottomNavBar(
        currentPage: _page,
        onSelectPage: (page) => _go(page),
      ),
      body: Column(
        children: [
          AppNavBar(
            currentPage: _page,
            onSelectPage: (page) => _go(page),
            onSearch: (query) => _go(AppPage.search, query: query),
            onOpenHit: _openHit,
            onMenu: () {},
          ),
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    MaxContent(
                      maxWidth: 1280,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              ...previousChildren,
                              ?currentChild,
                            ],
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey(
                            '${_page.name}-$_searchQuery-$_stockFilter-'
                            '$_donorFilter-$_requestFilter',
                          ),
                          child: _buildPage(),
                        ),
                      ),
                    ),
                    const AppFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

