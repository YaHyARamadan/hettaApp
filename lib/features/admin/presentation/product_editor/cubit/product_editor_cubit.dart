import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/domain/usecases/admin_catalog_usecases.dart';
import 'package:hetta/features/admin/presentation/product_editor/cubit/product_editor_state.dart';

/// ViewModel for adding or editing a product: the category list, the
/// picture upload and the save.
final class ProductEditorCubit extends Cubit<ProductEditorState> {
  ProductEditorCubit(this._categories, this._upload, this._save)
    : super(const ProductEditorState());

  final GetAdminCategoriesUseCase _categories;
  final UploadCatalogPictureUseCase _upload;
  final SaveProductUseCase _save;

  Future<void> start(String languageCode, {String imageUrl = ''}) async {
    emit(state.copyWith(imageUrl: imageUrl));
    final result = await _categories(languageCode);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(failure: failure)),
      (categories) => emit(state.copyWith(categories: categories)),
    );
  }

  Future<void> uploadPicture(
    Uint8List bytes, {
    required String extension,
  }) async {
    emit(state.copyWith(isUploading: true));
    final result = await _upload(bytes, extension: extension);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(isUploading: false, failure: failure)),
      (url) => emit(state.copyWith(isUploading: false, imageUrl: url)),
    );
  }

  Future<void> save(ManagedProduct product) async {
    if (state.isSaving || state.isUploading) return;
    emit(state.copyWith(isSaving: true));
    final result = await _save(product.copyWith(imageUrl: state.imageUrl));
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(isSaving: false, failure: failure)),
      (_) => emit(state.copyWith(isSaving: false, saved: true)),
    );
  }
}
