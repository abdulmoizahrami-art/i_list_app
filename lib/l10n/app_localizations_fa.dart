// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'آی‌لیست';

  @override
  String get onboardingTitle1 => 'شما هر روز به آن نیاز دارید';

  @override
  String get onboardingSubtitle1 => 'خرید خود را هوشمند کنید';

  @override
  String get onboardingContinue => 'ادامه دهید';

  @override
  String get onboardingTitle2 => 'چرا از این برنامه استفاده کنیم؟';

  @override
  String get onboardingSubtitle2 =>
      'ابتدا مبلغ هزینه روزانه خود را اضافه کنید و شروع به خرید کنید';

  @override
  String get onboardingStart => 'شروع کنید';

  @override
  String get listsTitle => 'آی لــــــیست';

  @override
  String get listsSubtitle => 'لیست و خریـد راحـت';

  @override
  String get searchListsHint => 'جستجوی لیست‌ها';

  @override
  String get sortLists => 'مرتب‌سازی';

  @override
  String get filterLists => 'فیلتر لیست‌ها';

  @override
  String get filterCurrency => 'ارز';

  @override
  String get filterBuyType => 'نوع خرید';

  @override
  String get filterAmount => 'مبلغ';

  @override
  String get filterAll => 'همه';

  @override
  String get filterBiggestAmount => 'بیشترین مبلغ';

  @override
  String get filterSmallestAmount => 'کمترین مبلغ';

  @override
  String get filterClear => 'پاک کردن فیلتر';

  @override
  String get listCurrencyLabel => 'ارز';

  @override
  String get sortNewest => 'جدیدترین';

  @override
  String get sortOldest => 'قدیمی‌ترین';

  @override
  String get sortNameAz => 'نام از الف تا ی';

  @override
  String get sortNameZa => 'نام از ی تا الف';

  @override
  String get sortHighestTotal => 'بیشترین مبلغ';

  @override
  String get sortLowestTotal => 'کمترین مبلغ';

  @override
  String get emptyListsTitle => 'خالی است';

  @override
  String get emptyListsBody =>
      'برای اضافه کردن برچسپ یا یادداشت\nروی دکمه افزودن + کلیک کنید.';

  @override
  String get emptyFilteredLists => 'لیستی با این فیلتر پیدا نشد.';

  @override
  String get addList => 'افزودن لیست';

  @override
  String get createListTitle => 'لیست جدید';

  @override
  String get editListTitle => 'ویرایش لیست';

  @override
  String get listNameLabel => 'نام لیست';

  @override
  String get listDetailsLabel => 'جزئیات (اختیاری)';

  @override
  String get listDateLabel => 'تاریخ';

  @override
  String get save => 'ذخیره';

  @override
  String get add => 'افزودن';

  @override
  String get confirm => 'تایید';

  @override
  String get cancel => 'لغو';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'ویرایش';

  @override
  String get addItem => 'افزودن مورد';

  @override
  String get createItemTitle => 'موارد خود را اضافه کنید!';

  @override
  String get editItemTitle => 'ویرایش مورد';

  @override
  String get itemNameLabel => 'نام';

  @override
  String get itemPriceLabel => 'قیمت';

  @override
  String get itemQuantityLabel => 'تعداد';

  @override
  String get itemImageLabel => 'تصویر';

  @override
  String get pickFromGallery => 'گالری';

  @override
  String get pickFromCamera => 'دوربین';

  @override
  String get removeImage => 'حذف تصویر';

  @override
  String get addImage => 'افزودن تصویر';

  @override
  String get changeImage => 'تغییر تصویر';

  @override
  String get emptyItemsTitle => 'یادداشت خالی است';

  @override
  String get emptyItemsBody => 'برای اضافه کردن مورد روی دکمه افزودن بزنید.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد',
      one: '۱ مورد',
      zero: 'بدون مورد',
    );
    return '$_temp0';
  }

  @override
  String get deleteListTitle => 'لیست حذف شود؟';

  @override
  String get deleteListBody =>
      'این لیست و همه موارد آن حذف می‌شوند. این کار قابل بازگشت نیست.';

  @override
  String get deleteItemTitle => 'مورد حذف شود؟';

  @override
  String get deleteItemBody => 'این مورد از لیست حذف می‌شود.';

  @override
  String get nameRequired => 'نام الزامی است';

  @override
  String get priceRequired => 'قیمت معتبر وارد کنید';

  @override
  String get priceNegative => 'قیمت نمی‌تواند منفی باشد';

  @override
  String get quantityRequired => 'تعداد معتبر وارد کنید';

  @override
  String get quantityTooSmall => 'تعداد باید بیشتر از صفر باشد';

  @override
  String get genericError => 'مشکلی پیش آمد. دوباره تلاش کنید.';

  @override
  String get imagePermissionError =>
      'دسترسی به عکس رد شد. می‌توانید آن را از تنظیمات فعال کنید.';

  @override
  String get imageSaveError => 'ذخیره تصویر ممکن نشد.';

  @override
  String get missingImage => 'تصویر پیدا نشد';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String get currencySymbol => '؋';

  @override
  String get walletTitle => 'کیف پول';

  @override
  String get themeLight => 'حالت روشن';

  @override
  String get themeDark => 'حالت تاریک';

  @override
  String get walletOpen => 'باز کردن کیف پول';

  @override
  String get walletBalance => 'موجودی';

  @override
  String get walletShowBalance => 'نمایش موجودی';

  @override
  String get walletHideBalance => 'پنهان کردن موجودی';

  @override
  String get walletIncome => 'درآمد';

  @override
  String get walletExpense => 'مصرف';

  @override
  String get walletAll => 'همه';

  @override
  String get walletAdd => 'افزودن معامله';

  @override
  String get walletAddIncome => 'افزودن درآمد';

  @override
  String get walletAddExpense => 'افزودن مصرف';

  @override
  String get walletEditIncome => 'ویرایش درآمد';

  @override
  String get walletEditExpense => 'ویرایش مصرف';

  @override
  String get walletHistory => 'تاریخچه';

  @override
  String get walletAmountLabel => 'مبلغ';

  @override
  String get walletTitleLabel => 'عنوان';

  @override
  String get walletNoteLabel => 'یادداشت (اختیاری)';

  @override
  String get walletDateLabel => 'تاریخ';

  @override
  String get dateYearLabel => 'سال';

  @override
  String get dateMonthLabel => 'ماه';

  @override
  String get dateDayLabel => 'روز';

  @override
  String get walletEmptyTitle => 'هنوز معامله‌ای نیست';

  @override
  String get walletEmptyBody =>
      'برای پیگیری کیف پول، درآمد یا مصرف اضافه کنید.';

  @override
  String get walletEmptyFiltered => 'معامله‌ای با این فیلتر پیدا نشد.';

  @override
  String get walletAmountRequired => 'مبلغ معتبر وارد کنید';

  @override
  String get walletAmountTooSmall => 'مبلغ باید بیشتر از صفر باشد';

  @override
  String get walletTitleRequired => 'عنوان الزامی است';

  @override
  String get walletShoppingExpense => 'خرید';

  @override
  String get walletDeleteTitle => 'معامله حذف شود؟';

  @override
  String get walletDeleteBody => 'این معامله از کیف پول حذف می‌شود.';

  @override
  String get walletChooseType => 'چه چیزی می‌خواهید اضافه کنید؟';

  @override
  String get walletAddCurrency => 'افزودن ارز';

  @override
  String get walletChooseCurrency => 'کدام ارز را اضافه می‌کنید؟';

  @override
  String get walletCurrencyUsd => 'دالر امریکایی';

  @override
  String get walletCurrencyIrr => 'ریال ایران';

  @override
  String get walletCurrencyAfn => 'افغانی';

  @override
  String get walletCurrencyEur => 'یورو';

  @override
  String get walletCurrencyPkr => 'روپیه پاکستان';

  @override
  String get walletNewCurrency => 'ارز جدید';

  @override
  String get walletCurrencyCodeLabel => 'کد ارز';

  @override
  String get walletCurrencyNameLabel => 'نام ارز';

  @override
  String get walletCurrencySymbolLabel => 'نشانه';

  @override
  String get walletCurrencyCodeInvalid => 'کد سه حرفی ارز را وارد کنید';

  @override
  String get walletCurrencyNameRequired => 'نام ارز الزامی است';

  @override
  String get walletCurrencySymbolRequired => 'نشانه ارز الزامی است';

  @override
  String get walletCurrencyExists => 'این ارز قبلاً اضافه شده است';

  @override
  String get shopOnline => 'خرید آنلاین';

  @override
  String get ifinaxTitle => 'آی‌فیناکس';

  @override
  String get icatalogTitle => 'آی‌کاتالوگ';

  @override
  String get ifinaxInfo => 'درباره آی‌فیناکس';

  @override
  String get ifinaxInfoBody =>
      'آی‌فیناکس نرم‌افزار فروشگاه، موجودی و فروش است. آی‌کاتالوگ ویترین آنلاین فروشگاه‌های نزدیک است تا کالا را ببینید و سفارش دهید. آی‌لیست خرید روزانه را می‌نویسد و به کاتالوگ وصل می‌شود.';

  @override
  String get ifinaxWebsite => 'وب‌سایت آی‌فیناکس';

  @override
  String get icatalogWebsite => 'وب‌سایت آی‌کاتالوگ';

  @override
  String get ifinaxPlayStore => 'گوگل پلی';

  @override
  String get ifinaxAppStore => 'اپ استور';

  @override
  String get openLinkError => 'باز کردن لینک ممکن نشد.';
}
