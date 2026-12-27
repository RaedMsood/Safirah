import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/helpers/flash_bar_helper.dart';
import '../../../../../core/helpers/localized_number_helper.dart';
import '../../../../../core/state/state.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/buttons/default_button.dart';
import '../../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../data/model/league_edit_models.dart';
import '../../data/model/league_model.dart';
import '../riverpod/riverpod.dart';
import '../widget/edit_league_constraints_banner_widget.dart';
import '../widget/edit_league_general_section_widget.dart';
import '../widget/edit_league_structure_section_widget.dart';

class EditLeaguePage extends ConsumerStatefulWidget {
  const EditLeaguePage({
    super.key,
    required this.leagueSyncId,
  });

  final String leagueSyncId;

  @override
  ConsumerState<EditLeaguePage> createState() => _EditLeaguePageState();
}

class _EditLeaguePageState extends ConsumerState<EditLeaguePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _subscriptionController = TextEditingController();
  final TextEditingController _teamsController = TextEditingController();
  final TextEditingController _mainPlayersController = TextEditingController();
  final TextEditingController _subPlayersController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  bool _seeded = false;
  String _selectedType = LeagueTypes.groups;
  String? _logoLocalPath;

  @override
  void dispose() {
    _nameController.dispose();
    _subscriptionController.dispose();
    _teamsController.dispose();
    _mainPlayersController.dispose();
    _subPlayersController.dispose();
    super.dispose();
  }

  void _seedFromLeague(LeagueModel league) {
    if (_seeded) return;
    _seeded = true;
    _nameController.text = league.name ?? '';
    _subscriptionController.text = league.subscriptionPrice ?? '';
    _teamsController.text = (league.maxTeams ?? 2).toString();
    _mainPlayersController.text = (league.maxMainPlayers ?? 5).toString();
    _subPlayersController.text = (league.maxSubPlayers ?? 0).toString();
    _selectedType = league.normalizedType;
    _logoLocalPath = league.logoLocalPath;
  }

  int get _parsedTeams =>
      LocalizedNumberHelper.parseInt(_teamsController.text) ?? 0;
  int get _parsedMain =>
      LocalizedNumberHelper.parseInt(_mainPlayersController.text) ?? 0;
  int get _parsedSub =>
      LocalizedNumberHelper.parseInt(_subPlayersController.text) ?? 0;

  Future<void> _pickLogo() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 900,
    );
    if (picked == null || !mounted) return;
    setState(() => _logoLocalPath = picked.path);
  }

  Future<void> _submit({
    required LeagueModel league,
    required LeagueEditConstraintsModel constraints,
  }) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (constraints.canEditStructure) {
      final err = constraints.validateCandidate(
        newMaxTeams: _parsedTeams,
        newMaxMain: _parsedMain,
        newMaxSub: _parsedSub,
      );
      if (err != null) {
        showFlashBarError(
          context: context,
          title: 'لا يمكن حفظ التعديل',
          text: err,
        );
        return;
      }
    }

    final normalizedPrice = LocalizedNumberHelper.normalizeNumericText(
      _subscriptionController.text,
    );

    final request = LeagueUpdateRequestModel(
      leagueSyncId: widget.leagueSyncId,
      name: _nameController.text.trim(),
      logoLocalPath:
          _logoLocalPath != league.logoLocalPath ? _logoLocalPath : null,
      subscriptionPrice: constraints.canEditStructure ? normalizedPrice : null,
      type: constraints.canEditStructure ? _selectedType : null,
      maxTeams: constraints.canEditStructure ? _parsedTeams : null,
      maxMainPlayers: constraints.canEditStructure ? _parsedMain : null,
      maxSubPlayers: constraints.canEditStructure ? _parsedSub : null,
    );

    final res = await ref
        .read(leagueUpdateProvider(widget.leagueSyncId).notifier)
        .submit(request);

    if (!mounted) return;
    res.fold(
      (err) => showFlashBarError(
        context: context,
        title: 'تعذر تحديث بيانات الدوري',
        text: LeagueEditApiErrors.extractMessage(err),
      ),
      (_) {
        showFlashBarSuccess(
          context: context,
          message: 'تم تحديث بيانات الدوري بنجاح',
        );
        Navigator.pop(context, true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final leagueAsync = ref.watch(leagueStreamProvider(widget.leagueSyncId));
    final constraintsState =
        ref.watch(leagueEditConstraintsProvider(widget.leagueSyncId));
    final updateState = ref.watch(leagueUpdateProvider(widget.leagueSyncId));

    final league = leagueAsync.asData?.value;
    if (league != null) {
      _seedFromLeague(league);
    }

    final constraints = constraintsState.data;
    final liveError = constraints.canEditStructure
        ? constraints.validateCandidate(
            newMaxTeams: _parsedTeams,
            newMaxMain: _parsedMain,
            newMaxSub: _parsedSub,
          )
        : null;
    final isSubmitting = updateState.stateData == States.loading;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const SecondaryAppBarWidget(title: 'تعديل بيانات الدوري'),
      body: SafeArea(
        child: league == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(14.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            EditLeagueConstraintsBannerWidget(
                              constraints: constraints,
                              candidateMaxTeams: _parsedTeams,
                              candidateMaxMain: _parsedMain,
                              candidateMaxSub: _parsedSub,
                              validationError: liveError,
                            ),
                            12.h.verticalSpace,
                            EditLeagueGeneralSectionWidget(
                              nameController: _nameController,
                              logoUrl: league.logoPath,
                              logoLocalPath: _logoLocalPath,
                              onPickLogo: _pickLogo,
                            ),
                            12.h.verticalSpace,
                            EditLeagueStructureSectionWidget(
                              enabled: constraints.canEditStructure,
                              selectedType: _selectedType,
                              onTypeChanged: (v) =>
                                  setState(() => _selectedType = v),
                              subscriptionPriceController:
                                  _subscriptionController,
                              teamsController: _teamsController,
                              mainPlayersController: _mainPlayersController,
                              subPlayersController: _subPlayersController,
                              onNumbersChanged: () => setState(() {}),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 12.h),
                    child: DefaultButtonWidget(
                      text: 'حفظ التعديلات',
                      isLoading: isSubmitting,
                      background: (liveError == null)
                          ? AppColors.primaryColor
                          : colors.surfaceElevated,
                      textColor: (liveError == null)
                          ? Colors.white
                          : colors.textMuted,
                      onPressed: (isSubmitting || liveError != null)
                          ? null
                          : () => _submit(
                                league: league,
                                constraints: constraints,
                              ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
