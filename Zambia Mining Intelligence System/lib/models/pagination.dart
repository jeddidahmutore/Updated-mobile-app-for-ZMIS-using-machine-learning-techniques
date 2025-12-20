import 'package:equatable/equatable.dart';

/// Pagination Metadata
/// Used for paginated list responses
class Pagination extends Equatable {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPreviousPage;

  const Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  /// Create from JSON
  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'] as int? ?? json['page'] as int? ?? 1,
      totalPages: json['total_pages'] as int? ?? json['pages'] as int? ?? 1,
      totalItems: json['total_items'] as int? ?? json['total'] as int? ?? 0,
      itemsPerPage: json['items_per_page'] as int? ?? json['per_page'] as int? ?? 20,
      hasNextPage: json['has_next_page'] as bool? ?? json['has_next'] as bool? ?? false,
      hasPreviousPage: json['has_previous_page'] as bool? ?? json['has_prev'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'total_pages': totalPages,
      'total_items': totalItems,
      'items_per_page': itemsPerPage,
      'has_next_page': hasNextPage,
      'has_previous_page': hasPreviousPage,
    };
  }

  /// Copy with
  Pagination copyWith({
    int? currentPage,
    int? totalPages,
    int? totalItems,
    int? itemsPerPage,
    bool? hasNextPage,
    bool? hasPreviousPage,
  }) {
    return Pagination(
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalItems: totalItems ?? this.totalItems,
      itemsPerPage: itemsPerPage ?? this.itemsPerPage,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
    );
  }

  @override
  List<Object?> get props => [
        currentPage,
        totalPages,
        totalItems,
        itemsPerPage,
        hasNextPage,
        hasPreviousPage,
      ];
}

/// Paginated Response
/// Combines data list with pagination metadata
class PaginatedResponse<T> extends Equatable {
  final List<T> items;
  final Pagination pagination;

  const PaginatedResponse({
    required this.items,
    required this.pagination,
  });

  /// Create from JSON
  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final itemsList = json['items'] as List<dynamic>? ?? json['data'] as List<dynamic>? ?? [];

    return PaginatedResponse<T>(
      items: itemsList.map((item) => fromJsonT(item as Map<String, dynamic>)).toList(),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>? ?? json),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson(Map<String, dynamic> Function(T) toJsonT) {
    return {
      'items': items.map((item) => toJsonT(item)).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [items, pagination];
}

/// Paginated Data
/// Simple paginated data structure for API responses
class PaginatedData<T> extends Equatable {
  final List<T> items;
  final int total;
  final int page;
  final int perPage;
  final int totalPages;

  const PaginatedData({
    required this.items,
    required this.total,
    required this.page,
    required this.perPage,
    required this.totalPages,
  });

  @override
  List<Object?> get props => [items, total, page, perPage, totalPages];
}
