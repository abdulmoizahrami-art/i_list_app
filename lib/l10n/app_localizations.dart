import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Ilist'**
  String get appTitle;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'You need this every day'**
  String get onboardingTitle1;

  /// No description provided for @onboardingSubtitle1.
  ///
  /// In en, this message translates to:
  /// **'Make your shopping smart'**
  String get onboardingSubtitle1;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Why use this app?'**
  String get onboardingTitle2;

  /// No description provided for @onboardingSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'Add your daily expense amount and start buying.'**
  String get onboardingSubtitle2;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @listsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get listsTitle;

  /// No description provided for @listsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lists & shopping'**
  String get listsSubtitle;

  /// No description provided for @searchListsHint.
  ///
  /// In en, this message translates to:
  /// **'Search lists'**
  String get searchListsHint;

  /// No description provided for @sortLists.
  ///
  /// In en, this message translates to:
  /// **'Sort lists'**
  String get sortLists;

  /// No description provided for @filterLists.
  ///
  /// In en, this message translates to:
  /// **'Filter lists'**
  String get filterLists;

  /// No description provided for @filterCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get filterCurrency;

  /// No description provided for @filterBuyType.
  ///
  /// In en, this message translates to:
  /// **'Buy type'**
  String get filterBuyType;

  /// No description provided for @filterAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get filterAmount;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterBiggestAmount.
  ///
  /// In en, this message translates to:
  /// **'Biggest amount'**
  String get filterBiggestAmount;

  /// No description provided for @filterSmallestAmount.
  ///
  /// In en, this message translates to:
  /// **'Smallest amount'**
  String get filterSmallestAmount;

  /// No description provided for @filterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get filterClear;

  /// No description provided for @listCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get listCurrencyLabel;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// No description provided for @sortNameAz.
  ///
  /// In en, this message translates to:
  /// **'Name A–Z'**
  String get sortNameAz;

  /// No description provided for @sortNameZa.
  ///
  /// In en, this message translates to:
  /// **'Name Z–A'**
  String get sortNameZa;

  /// No description provided for @sortHighestTotal.
  ///
  /// In en, this message translates to:
  /// **'Highest total'**
  String get sortHighestTotal;

  /// No description provided for @sortLowestTotal.
  ///
  /// In en, this message translates to:
  /// **'Lowest total'**
  String get sortLowestTotal;

  /// No description provided for @emptyListsTitle.
  ///
  /// In en, this message translates to:
  /// **'No shopping lists yet'**
  String get emptyListsTitle;

  /// No description provided for @emptyListsBody.
  ///
  /// In en, this message translates to:
  /// **'Create your first shopping list to start tracking your purchases.'**
  String get emptyListsBody;

  /// No description provided for @emptyFilteredLists.
  ///
  /// In en, this message translates to:
  /// **'No lists match this filter.'**
  String get emptyFilteredLists;

  /// No description provided for @addList.
  ///
  /// In en, this message translates to:
  /// **'Add list'**
  String get addList;

  /// No description provided for @createListTitle.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get createListTitle;

  /// No description provided for @editListTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get editListTitle;

  /// No description provided for @listNameLabel.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listNameLabel;

  /// No description provided for @listDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get listDetailsLabel;

  /// No description provided for @listDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get listDateLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @createItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your items!'**
  String get createItemTitle;

  /// No description provided for @editItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItemTitle;

  /// No description provided for @itemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itemNameLabel;

  /// No description provided for @itemPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get itemPriceLabel;

  /// No description provided for @itemQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get itemQuantityLabel;

  /// No description provided for @itemImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get itemImageLabel;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get pickFromGallery;

  /// No description provided for @pickFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get pickFromCamera;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImage;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get addImage;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get changeImage;

  /// No description provided for @emptyItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'This list is empty'**
  String get emptyItemsTitle;

  /// No description provided for @emptyItemsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap add to add a label or note.'**
  String get emptyItemsBody;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String itemCount(int count);

  /// No description provided for @deleteListTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete list?'**
  String get deleteListTitle;

  /// No description provided for @deleteListBody.
  ///
  /// In en, this message translates to:
  /// **'This list and all of its items will be removed. This cannot be undone.'**
  String get deleteListBody;

  /// No description provided for @deleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete item?'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemBody.
  ///
  /// In en, this message translates to:
  /// **'This item will be removed from the list.'**
  String get deleteItemBody;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @priceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get priceRequired;

  /// No description provided for @priceNegative.
  ///
  /// In en, this message translates to:
  /// **'Price cannot be negative'**
  String get priceNegative;

  /// No description provided for @quantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get quantityRequired;

  /// No description provided for @quantityTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than zero'**
  String get quantityTooSmall;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @imagePermissionError.
  ///
  /// In en, this message translates to:
  /// **'Photo permission was denied. You can enable it in Settings.'**
  String get imagePermissionError;

  /// No description provided for @imageSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the image.'**
  String get imageSaveError;

  /// No description provided for @missingImage.
  ///
  /// In en, this message translates to:
  /// **'Image not found'**
  String get missingImage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'AFN'**
  String get currencySymbol;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get themeDark;

  /// No description provided for @walletOpen.
  ///
  /// In en, this message translates to:
  /// **'Open wallet'**
  String get walletOpen;

  /// No description provided for @walletBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get walletBalance;

  /// No description provided for @walletShowBalance.
  ///
  /// In en, this message translates to:
  /// **'Show balance'**
  String get walletShowBalance;

  /// No description provided for @walletHideBalance.
  ///
  /// In en, this message translates to:
  /// **'Hide balance'**
  String get walletHideBalance;

  /// No description provided for @walletIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get walletIncome;

  /// No description provided for @walletExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get walletExpense;

  /// No description provided for @walletAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get walletAll;

  /// No description provided for @walletAdd.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get walletAdd;

  /// No description provided for @walletAddIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get walletAddIncome;

  /// No description provided for @walletAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get walletAddExpense;

  /// No description provided for @walletEditIncome.
  ///
  /// In en, this message translates to:
  /// **'Edit income'**
  String get walletEditIncome;

  /// No description provided for @walletEditExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get walletEditExpense;

  /// No description provided for @walletHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get walletHistory;

  /// No description provided for @walletAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get walletAmountLabel;

  /// No description provided for @walletTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get walletTitleLabel;

  /// No description provided for @walletNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get walletNoteLabel;

  /// No description provided for @walletDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get walletDateLabel;

  /// No description provided for @dateYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get dateYearLabel;

  /// No description provided for @dateMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get dateMonthLabel;

  /// No description provided for @dateDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dateDayLabel;

  /// No description provided for @walletEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get walletEmptyTitle;

  /// No description provided for @walletEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add income or an expense to start tracking your wallet.'**
  String get walletEmptyBody;

  /// No description provided for @walletEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No transactions match this filter.'**
  String get walletEmptyFiltered;

  /// No description provided for @walletAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get walletAmountRequired;

  /// No description provided for @walletAmountTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero'**
  String get walletAmountTooSmall;

  /// No description provided for @walletTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get walletTitleRequired;

  /// No description provided for @walletShoppingExpense.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get walletShoppingExpense;

  /// No description provided for @walletDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get walletDeleteTitle;

  /// No description provided for @walletDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This transaction will be removed from your wallet.'**
  String get walletDeleteBody;

  /// No description provided for @walletChooseType.
  ///
  /// In en, this message translates to:
  /// **'What do you want to add?'**
  String get walletChooseType;

  /// No description provided for @walletAddCurrency.
  ///
  /// In en, this message translates to:
  /// **'Add currency'**
  String get walletAddCurrency;

  /// No description provided for @walletChooseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Which currency do you want to add?'**
  String get walletChooseCurrency;

  /// No description provided for @walletCurrencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get walletCurrencyUsd;

  /// No description provided for @walletCurrencyIrr.
  ///
  /// In en, this message translates to:
  /// **'Iranian Rial'**
  String get walletCurrencyIrr;

  /// No description provided for @walletCurrencyAfn.
  ///
  /// In en, this message translates to:
  /// **'Afghani'**
  String get walletCurrencyAfn;

  /// No description provided for @walletCurrencyEur.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get walletCurrencyEur;

  /// No description provided for @walletCurrencyPkr.
  ///
  /// In en, this message translates to:
  /// **'Pakistani Rupee'**
  String get walletCurrencyPkr;

  /// No description provided for @walletNewCurrency.
  ///
  /// In en, this message translates to:
  /// **'New currency'**
  String get walletNewCurrency;

  /// No description provided for @walletCurrencyCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency code'**
  String get walletCurrencyCodeLabel;

  /// No description provided for @walletCurrencyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency name'**
  String get walletCurrencyNameLabel;

  /// No description provided for @walletCurrencySymbolLabel.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get walletCurrencySymbolLabel;

  /// No description provided for @walletCurrencyCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 3-letter currency code'**
  String get walletCurrencyCodeInvalid;

  /// No description provided for @walletCurrencyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Currency name is required'**
  String get walletCurrencyNameRequired;

  /// No description provided for @walletCurrencySymbolRequired.
  ///
  /// In en, this message translates to:
  /// **'Currency symbol is required'**
  String get walletCurrencySymbolRequired;

  /// No description provided for @walletCurrencyExists.
  ///
  /// In en, this message translates to:
  /// **'This currency is already added'**
  String get walletCurrencyExists;

  /// No description provided for @shopOnline.
  ///
  /// In en, this message translates to:
  /// **'Shop online'**
  String get shopOnline;

  /// No description provided for @ifinaxTitle.
  ///
  /// In en, this message translates to:
  /// **'iFinaX'**
  String get ifinaxTitle;

  /// No description provided for @icatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'iCatalog'**
  String get icatalogTitle;

  /// No description provided for @ifinaxInfo.
  ///
  /// In en, this message translates to:
  /// **'About iFinaX'**
  String get ifinaxInfo;

  /// No description provided for @ifinaxInfoBody.
  ///
  /// In en, this message translates to:
  /// **'iFinaX is store, inventory, and sales software. iCatalog is the online storefront for nearby shops so you can browse items and order. iList writes the daily shopping list and connects to the catalog.'**
  String get ifinaxInfoBody;

  /// No description provided for @ifinaxWebsite.
  ///
  /// In en, this message translates to:
  /// **'iFinaX website'**
  String get ifinaxWebsite;

  /// No description provided for @icatalogWebsite.
  ///
  /// In en, this message translates to:
  /// **'iCatalog website'**
  String get icatalogWebsite;

  /// No description provided for @ifinaxPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get ifinaxPlayStore;

  /// No description provided for @ifinaxAppStore.
  ///
  /// In en, this message translates to:
  /// **'App Store'**
  String get ifinaxAppStore;

  /// No description provided for @openLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get openLinkError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
