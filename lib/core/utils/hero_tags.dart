/// Centralized Unique Hero Tag generator guaranteeing stable and non-conflicting Hero tags across screens
class HeroTags {
  static String outletAvatar(String id) => 'hero_outlet_avatar_${id.isNotEmpty ? id : "default"}';
  static String outletName(String id) => 'hero_outlet_name_${id.isNotEmpty ? id : "default"}';
  static String orderCard(String id) => 'hero_order_card_${id.isNotEmpty ? id : "default"}';
  static String leaveCard(String id) => 'hero_leave_card_${id.isNotEmpty ? id : "default"}';
  static String expenseCard(String id) => 'hero_expense_card_${id.isNotEmpty ? id : "default"}';
  static const String userAvatar = 'hero_user_profile_avatar';
}
