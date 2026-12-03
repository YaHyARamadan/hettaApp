import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/shared/domain/entities/category.dart';

final class ProductEditorState extends Equatable {
  const ProductEditorState({
    this.categories = const [],
    this.imageUrl = '',
    this.isUploading = false,
    this.isSaving = false,
    this.saved = false,
    this.failure,
  });

  final List<Category> categories;
  final String imageUrl;
  final bool isUploading;
  final bool isSaving;
  final bool saved;
  final Failure? failure;

  ProductEditorState copyWith({
    List<Category>? categories,
    String? imageUrl,
    bool? isUploading,
    bool? isSaving,
    bool? saved,
    Failure? failure,
  }) => ProductEditorState(
    categories: categories ?? this.categories,
    imageUrl: imageUrl ?? this.imageUrl,
    isUploading: isUploading ?? this.isUploading,
    isSaving: isSaving ?? this.isSaving,
    saved: saved ?? this.saved,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    categories,
    imageUrl,
    isUploading,
    isSaving,
    saved,
    failure,
  ];
}
