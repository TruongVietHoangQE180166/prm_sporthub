import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_voucher_model.dart';
import '../../view_models/theme_view_model.dart';

class PricingInfoSection extends StatelessWidget {
  final int pricePerHour;
  final List<DateTime> selectedTimeSlots;
  final UserVoucher? selectedVoucher;
  final bool isVoucherApplied;
  final String Function(int) formatCurrency;
  final String Function(List<DateTime>) calculateTotalPrice;
  final String Function(UserVoucher) calculateVoucherDiscount;
  final String Function() calculateTotalPriceWithVoucher;

  const PricingInfoSection({
    super.key,
    required this.pricePerHour,
    required this.selectedTimeSlots,
    required this.selectedVoucher,
    required this.isVoucherApplied,
    required this.formatCurrency,
    required this.calculateTotalPrice,
    required this.calculateVoucherDiscount,
    required this.calculateTotalPriceWithVoucher,
  });

  @override
  Widget build(BuildContext context) {
    final themeViewModel = Provider.of<ThemeViewModel>(context);
    final isDarkMode = themeViewModel.isDarkMode;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.grey[600]! : Colors.grey[200]!
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Thông tin thanh toán',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          // Price per hour
          _buildPricingRow(
            label: 'Đơn giá',
            value: '${formatCurrency(pricePerHour)}đ/giờ',
            isEmphasized: false,
            isDarkMode: isDarkMode,
          ),
          const SizedBox(height: 12),
          // Total duration
          _buildPricingRow(
            label: 'Tổng thời lượng',
            value: '${_calculateTotalHours(selectedTimeSlots)} giờ',
            isEmphasized: false,
            isDarkMode: isDarkMode,
          ),
          const SizedBox(height: 12),
          // Voucher discount (only shown if a voucher is applied)
          if (selectedVoucher != null && isVoucherApplied)
            _buildPricingRow(
              label: 'Giảm giá',
              value: '-${calculateVoucherDiscount(selectedVoucher!)}đ',
              isEmphasized: false,
              isDarkMode: isDarkMode,
            ),
          // Voucher info (only shown if a voucher is applied)
          if (selectedVoucher != null && isVoucherApplied)
            _buildVoucherInfoRow(isDarkMode),
          Divider(
            height: 24,
            thickness: 1,
            color: isDarkMode ? Colors.grey[600] : Colors.grey
          ),
          // Total price (emphasized)
          _buildPricingRow(
            label: 'Tổng tiền',
            value: '${calculateTotalPriceWithVoucher()}đ',
            isEmphasized: true,
            isDarkMode: isDarkMode,
          ),
        ],
      ),
    );
  }

  int _calculateTotalHours(List<DateTime> timeSlots) {
    return timeSlots.length;
  }

  // Build a pricing row with optional emphasis
  Widget _buildPricingRow({
    required String label,
    required String value,
    required bool isEmphasized,
    required bool isDarkMode,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isEmphasized ? 16 : 14,
              fontWeight: isEmphasized ? FontWeight.w700 : FontWeight.w500,
              color: isEmphasized
                  ? (isDarkMode ? Colors.white : Colors.black87)
                  : (isDarkMode ? Colors.white70 : Colors.grey[700]),
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isEmphasized ? 20 : 16,
            fontWeight: isEmphasized ? FontWeight.w800 : FontWeight.w600,
            color: isEmphasized
                ? const Color(0xFF7FD957)
                : (isDarkMode ? Colors.white : Colors.black87),
          ),
        ),
      ],
    );
  }

  // Build voucher info row
  Widget _buildVoucherInfoRow(bool isDarkMode) {
    if (selectedVoucher == null || !isVoucherApplied) return const SizedBox.shrink();

    final originalPrice = calculateTotalPrice(selectedTimeSlots);
    final originalPriceInt = int.parse(originalPrice.replaceAll(',', ''));
    final minOrderValue = selectedVoucher!.voucher.minOrderValue.toInt();

    // Check if the order meets the minimum requirement
    final isEligible = originalPriceInt >= minOrderValue;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            isEligible ? Icons.check_circle : Icons.error,
            size: 16,
            color: isEligible ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isEligible
                  ? 'Đơn hàng đủ điều kiện áp dụng voucher'
                  : 'Đơn hàng cần tối thiểu ${formatCurrency(minOrderValue)}đ để áp dụng voucher',
              style: TextStyle(
                fontSize: 12,
                color: isEligible ? Colors.green : Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}