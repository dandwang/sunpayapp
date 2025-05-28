import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/widgets/views.dart';

class CountryCode {
  CountryCode({
    required this.name,
    required this.code
  });
  factory CountryCode.from(Map object) {
    return CountryCode(
      name: object['name'],
      code: object['code']
    );
  }

  final String name;
  final String code;
}

Future<CountryCode?> showCountryPicker({
  required BuildContext context,
  String? selectedCountry,
  bool showDialCode = true,
}) async {
  return showModalBottomSheet(
    context: context, 
    scrollControlDisabledMaxHeightRatio: 0.9,
    builder: (_) {
      return _CountryPickerPage(
        selectedCountry: selectedCountry,
        showDialCode: showDialCode,
      );
    },
  );
}

class _CountryPickerPage extends StatelessWidget {
  const _CountryPickerPage({ 
    this.selectedCountry,
    required this.showDialCode
  });
  final String? selectedCountry;
  final bool showDialCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Area Code'),
        automaticallyImplyLeading: false,
        actions: const [
          CloseButton(),
          SizedBox(width: 5,),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _SearchBar(),
            Expanded(
              child: _CountriesFetch(
                selectedCountry: selectedCountry,
                showDialCode: showDialCode,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextInputView(
      margin: const EdgeInsets.symmetric(horizontal: 17),
      leading: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Image.asset('assets/search.png'),
      ),
      placeholder: t.common.search,
      onChanged: (text) {},
    );
  }
}

class _CountriesFetch extends ConsumerWidget {
  const _CountriesFetch({ 
    this.selectedCountry,
    required this.showDialCode
  });
  final String? selectedCountry;
  final bool showDialCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countries = ref.watch(apiGetCountryListProviderProvider);
    return switch (countries) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => _Countries(
        countries: value,
        selectedCountry: selectedCountry,
        showDialCode: showDialCode,
      ),
      _ => _FailedWidget()
    };
  }
}

class _Countries extends ConsumerWidget {
  const _Countries({ 
    required this.countries,
    this.selectedCountry,
    required this.showDialCode
  });
  final List<CountryCode> countries;
  final String? selectedCountry;
  final bool showDialCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyword = ref.watch(inputProvider(InputFamilies.countryCode));
    final filters = countries.where(
      (e) => e.code.contains(keyword) || e.name.contains(keyword)
    ).toList();
    return Column(
      children: [
        Flexible(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.greyBB),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  filters.length,
                  (index) {
                    return Column(
                      children: [
                        _CountryTile(
                          country: filters[index],
                          selected: filters[index].code == selectedCountry,
                          showDialCode: showDialCode,
                        ),
                        if (index != filters.length - 1)
                          const Divider(
                            height: 1, 
                            thickness: 0, 
                            color: AppColors.greyC5,
                            indent: 15,
                            endIndent: 15,
                          )
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CountryTile extends ConsumerWidget {
  const _CountryTile({ 
    required this.country,
    this.selected = false,
    required this.showDialCode
  });
  final CountryCode country;
  final bool selected;
  final bool showDialCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    var text = country.name;
    if (showDialCode) {
      text = '$text (+${country.code})';
    }
    return ListTile(
      title: Text(
        text,
        style: textTheme.bodyMedium,
      ),
      trailing: selected
        ? Image.asset('assets/checked.png', color: AppColors.primary,)
        : null,
      onTap: () {
        Navigator.of(context).pop(country);
      },
    );
  }
}

class _FailedWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/empty_box.png'),
        const SizedBox(height: 5),
        Text(
          t.common.networkError,
          style: const TextStyle(color: AppColors.grey8F),
        ),
        FilledButton(
          onPressed: () => ref.refresh(apiGetCountryListProviderProvider),
          child: Text(t.common.reload),
        )
      ],
    );
  }
}
