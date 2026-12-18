import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../data/food_catalog.dart';
import '../data/food_models.dart';
import '../data/open_food_facts_service.dart';
import '../state/calora_state.dart';
import '../widgets/calora_painters.dart';

class FoodSearchScreen extends StatefulWidget {
  final CaloraState state;

  const FoodSearchScreen({super.key, required this.state});

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  FoodCategory _category = FoodCategory.all;
  MealSlot _slot = MealSlot.breakfast;
  String? _expandedId = 'tam_bugday';
  bool _byGram = false;
  double _qty = 1.0;
  double _customGrams = 100.0;

  bool _searchingOnline = false;
  List<FoodItem> _onlineResults = [];
  String _lastOnlineQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<FoodItem> get _filteredLocal {
    final q = _searchCtrl.text.trim();
    final list = kFoodCatalog.where((item) {
      if (_category != FoodCategory.all && item.category != _category) return false;
      return item.matchesQuery(q);
    }).toList();

    // Prioritize user's culture first while keeping ALL cross-cultural dishes findable!
    list.sort((a, b) => a.regionPriority(widget.state.region).compareTo(b.regionPriority(widget.state.region)));
    return list;
  }

  Future<void> _runOnlineSearch() async {
    final q = _searchCtrl.text.trim();
    if (q.length < 2) return;
    setState(() {
      _searchingOnline = true;
      _lastOnlineQuery = q;
    });
    final res = await OpenFoodFactsService.searchOnline(q, widget.state.region);
    if (!mounted) return;
    setState(() {
      _onlineResults = res;
      _searchingOnline = false;
    });
  }

  void _selectItem(FoodItem item) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_expandedId == item.id) {
        _expandedId = null;
      } else {
        _expandedId = item.id;
        _byGram = false;
        _qty = 1.0;
        _customGrams = item.servingGrams;
      }
    });
  }

  void _logItem(FoodItem item) {
    final tr = CaloraI18n.isTR(widget.state.region);
    final added = widget.state.addFoodMeal(
      food: item,
      slot: _slot,
      byGram: _byGram,
      qty: _qty,
      customGrams: _customGrams,
    );
    setState(() => _expandedId = null);
    showCaloraUndoPill(
      context,
      message: tr ? '✓ ${item.displayName(widget.state.region)} eklendi' : '✓ Added ${item.displayName(widget.state.region)}',
      undoLabel: tr ? 'Geri Al' : 'Undo',
      onUndo: () => widget.state.removeMeal(added.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = CaloraI18n.isTR(widget.state.region);
    final localItems = _filteredLocal;
    final allItems = [...localItems, if (_searchCtrl.text.trim() == _lastOnlineQuery) ..._onlineResults];

    return Scaffold(
      backgroundColor: context.cBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header with Back + Crisp Vector AI Camera Scan Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: context.cSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: context.cBorder),
                      ),
                      child: Icon(Icons.arrow_back_rounded, size: 20, color: context.cInk),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr ? 'Besin & Öğün Ara' : 'Search Foods & Meals',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: context.cInk),
                        ),
                        Text(
                          tr
                              ? '${kFoodCatalog.length}+ TR, Avrupa & Global besin'
                              : '${kFoodCatalog.length}+ Global, EU & TR foods',
                          style: TextStyle(fontSize: 11.5, color: context.cInk2),
                        ),
                      ],
                    ),
                  ),
                  // Crisp Vector AI Viewfinder Camera CTA (no crude emoji!)
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.state.setTab(2);
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [CaloraColors.emerald, CaloraColors.emeraldDark]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.center_focus_weak_rounded, color: Colors.white, size: 17),
                          const SizedBox(width: 5),
                          Text(
                            tr ? 'AI Tara' : 'AI Scan',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search Input Box
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _runOnlineSearch(),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: context.cInk),
                decoration: InputDecoration(
                  hintText: tr ? 'Ekmek, çay, elma, kruvasan, döner, tavuk...' : 'Bread, tea, apple, croissant, döner, chicken...',
                  hintStyle: TextStyle(fontSize: 13, color: context.cInk3),
                  prefixIcon: Icon(Icons.search_rounded, color: context.cEmerald),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded, size: 18, color: context.cInk3),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _onlineResults = []);
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: context.cSurface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: context.cBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: context.cBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: CaloraColors.emerald, width: 1.6),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Meal Slot Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: MealSlot.values.map((slot) {
                  final active = _slot == slot;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _slot = slot);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: active ? CaloraColors.emerald : context.cSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: active ? CaloraColors.emerald : context.cBorder),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            mealSlotLabel(slot, widget.state.region),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: active ? Colors.white : context.cInk2,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),

            // Horizontal Category Filter Pills
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: FoodCategory.values.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, idx) {
                  final cat = FoodCategory.values[idx];
                  final active = _category == cat;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _category = cat);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: active ? context.cEmeraldSoft : context.cSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: active ? CaloraColors.emerald : context.cBorder),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${foodCategoryIcon(cat)} ${foodCategoryLabel(cat, widget.state.region)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active ? context.cEmerald : context.cInk,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Results List + OpenFoodFacts Live Global Search Footer
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: allItems.length + (_searchCtrl.text.trim().length >= 2 ? 1 : 0),
                itemBuilder: (_, index) {
                  if (index == allItems.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: OutlinedButton.icon(
                        onPressed: _searchingOnline ? null : _runOnlineSearch,
                        icon: _searchingOnline
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.public_rounded, size: 18),
                        label: Text(
                          _searchingOnline
                              ? (tr ? 'Küresel veritabanında aranıyor...' : 'Searching OpenFoodFacts...')
                              : (tr
                                  ? '"${_searchCtrl.text.trim()}" için Çevrimiçi Global Ara (3M+ Ürün)'
                                  : 'Search "${_searchCtrl.text.trim()}" Online (3M+ Products)'),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.cEmerald,
                          side: const BorderSide(color: CaloraColors.emerald),
                          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    );
                  }

                  final item = allItems[index];
                  final expanded = _expandedId == item.id;
                  final calc = item.computeMacros(byGram: _byGram, qty: _qty, customGrams: _customGrams);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.cSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: expanded ? CaloraColors.emerald : context.cBorder,
                          width: expanded ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => _selectItem(item),
                            borderRadius: BorderRadius.circular(18),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(12)),
                                    alignment: Alignment.center,
                                    child: Text(item.icon, style: const TextStyle(fontSize: 20)),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.displayName(widget.state.region),
                                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: context.cInk),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '1 ${item.displayUnit(widget.state.region)} (${item.servingGrams.round()}g) • P ${item.protein.toStringAsFixed(1)}g',
                                          style: TextStyle(fontSize: 11.5, color: context.cInk2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${item.kcal.round()}',
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: context.cEmerald),
                                      ),
                                      Text('kcal', style: TextStyle(fontSize: 11, color: context.cInk3)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Expandable Portion / Gram Picker
                          if (expanded)
                            Container(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                              child: Column(
                                children: [
                                  Divider(color: context.cBorder, height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _UnitSwitchBtn(
                                          label: item.displayUnit(widget.state.region),
                                          active: !_byGram,
                                          onTap: () => setState(() => _byGram = false),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _UnitSwitchBtn(
                                          label: tr ? 'Gram (g)' : 'Grams (g)',
                                          active: _byGram,
                                          onTap: () => setState(() => _byGram = true),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      _StepCircleBtn(
                                        icon: Icons.remove_rounded,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          setState(() {
                                            if (_byGram) {
                                              _customGrams = (_customGrams - 25).clamp(10, 1500);
                                            } else {
                                              _qty = (_qty - 0.5).clamp(0.5, 15.0);
                                            }
                                          });
                                        },
                                      ),
                                      Column(
                                        children: [
                                          Text(
                                            _byGram
                                                ? '${_customGrams.round()} g'
                                                : '${_qty == _qty.roundToDouble() ? _qty.round() : _qty} ${item.displayUnit(widget.state.region)}',
                                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: context.cInk),
                                          ),
                                          Text(
                                            '${calc.kcal} kcal • P ${calc.p}g • K ${calc.c}g • Y ${calc.f}g',
                                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: context.cEmerald),
                                          ),
                                        ],
                                      ),
                                      _StepCircleBtn(
                                        icon: Icons.add_rounded,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          setState(() {
                                            if (_byGram) {
                                              _customGrams = (_customGrams + 25).clamp(10, 1500);
                                            } else {
                                              _qty = (_qty + 0.5).clamp(0.5, 15.0);
                                            }
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => _logItem(item),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: CaloraColors.emerald,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                      ),
                                      child: Text(
                                        '${mealSlotAddCta(_slot, widget.state.region)} (+${calc.kcal} kcal)',
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                  ),
                                ],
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
    );
  }
}

class _UnitSwitchBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _UnitSwitchBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: active ? context.cEmeraldSoft : context.cSurface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? CaloraColors.emerald : Colors.transparent),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: active ? context.cEmerald : context.cInk2),
        ),
      ),
    );
  }
}

class _StepCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: context.cSurface2, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 20, color: context.cInk),
      ),
    );
  }
}
