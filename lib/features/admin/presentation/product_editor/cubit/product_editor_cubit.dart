import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/data/admin_service.dart';
import 'package:hetta/features/admin/domain/entities/managed_product.dart';
import 'package:hetta/features/admin/presentation/product_editor/cubit/product_editor_state.dart';
import 'package:hetta/shared/domain/entities/category.dart';

final class ProductEditorCubit extends Cubit<ProductEditorState> {
  ProductEditorCubit() : super(const ProductEditorState());

  final AdminService _service = AdminService();

  Future<void> start(String languageCode, {String imageUrl = ''}) async {
    emit(state.copyWith(imageUrl: imageUrl));
    try {
      final List<Category> categories = await _service.getCategories(
        languageCode,
      );
      if (isClosed) return;
      emit(state.copyWith(categories: categories));
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(failure: toFailure(error)));
    }
  }

  Future<void> uploadPicture(
    Uint8List bytes, {
    required String extension,
  }) async {
    emit(state.copyWith(isUploading: true));
    try {
      final String url = await _service.uploadPicture(
        bytes,
        extension: extension,
      );
      if (isClosed) return;
      emit(state.copyWith(isUploading: false, imageUrl: url));
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isUploading: false, failure: toFailure(error)));
    }
  }

  Future<void> save(ManagedProduct product) async {
    if (state.isSaving || state.isUploading) return;
    emit(state.copyWith(isSaving: true));
    try {
      await _service.saveProduct(product.copyWith(imageUrl: state.imageUrl));
      if (isClosed) return;
      emit(state.copyWith(isSaving: false, saved: true));
    } catch (error) {
      if (isClosed) return;
      emit(state.copyWith(isSaving: false, failure: toFailure(error)));
    }
  }
}
