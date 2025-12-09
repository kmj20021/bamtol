import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:bamtol_market_app/routes/app_routes.dart';
import 'package:bamtol_market_app/services/sell_service.dart';

class SellScreen extends StatefulWidget {
  const SellScreen({Key? key}) : super(key: key);

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  // 텍스트 컨트롤러
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  
  // ===== 🔥 서비스 로직: 상품 등록 관련 비즈니스 로직 처리 =====
  final SellService _sellService = SellService();
  // ===========================================================
  
  // 상태 관리 변수들
  bool _isFree = false; // 나눔 여부
  List<String> _images = []; // 이미지 목록
  bool _isPublishing = false; // 게시 중 여부
  String? _selectedCategory; // 선택된 카테고리

  @override
  void initState() {
    super.initState();
    // 가격 입력 필드에 포맷팅 리스너 추가
    _priceController.addListener(_formatPrice);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _contentController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // 가격 포맷팅 (천 단위 콤마)
  void _formatPrice() {
    String text = _priceController.text.replaceAll(',', '');
    if (text.isNotEmpty) {
      final number = int.tryParse(text);
      if (number != null) {
        final formatted = number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
        if (formatted != _priceController.text) {
          _priceController.value = TextEditingValue(
            text: formatted,
            selection: TextSelection.collapsed(offset: formatted.length),
          );
        }
      }
    }
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade800,
        title: const Text(
          '작성 취소',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '작성중인 내용이 사라집니다.\n정말 나가시겠습니까?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              '계속 작성',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // 대화상자 닫기
              Get.offAllNamed(AppRoutes.home); // 홈으로 이돘
            },
            child: const Text(
              '나가기',
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  void _addImage() {
    // ===== 🔥 서비스 로직 호출: 이미지 추가 가능 여부 확인 =====
    if (!_sellService.canAddImage(_images.length)) {
      // ============================================================
      Get.snackbar(
        '이미지 제한',
        '이미지는 최대 ${SellService.maxImageCount}개까지 추가할 수 있습니다',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    // 이미지 추가 로직 (추후 image_picker로 구현 가능)
    setState(() {
      _images.add('assets/images/placeholder_${_images.length}.png');
    });
    
    Get.snackbar(
      '이미지 추가',
      '이미지가 추가되었습니다 (${_images.length}/${SellService.maxImageCount})',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 1),
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  // 카테고리 선택 다이얼로그
  void _selectCategory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade800,
        title: const Text(
          '카테고리 선택',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: SellService.categories.length,
            itemBuilder: (context, index) {
              final category = SellService.categories[index];
              final isSelected = category == _selectedCategory;
              
              return ListTile(
                title: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.orange : Colors.white,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check, color: Colors.orange)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                  Get.back();
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              '취소',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  void _selectLocation() {
    // 거래 희망 장소 선택 팝업
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade800,
        title: const Text(
          '거래 희망 장소',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: _locationController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: '예) 아리동 카페거리',
            hintStyle: TextStyle(color: Colors.grey.shade600),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade700),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.orange),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              '취소',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              setState(() {});
            },
            child: const Text(
              '확인',
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  void _publish() async {
    // ===== 🔥 서비스 로직 호출: 입력 데이터 유효성 검사 =====
    final validationError = _sellService.validateInput(
      // ==========================================================
      title: _titleController.text,
      category: _selectedCategory,
      price: _priceController.text,
      isFree: _isFree,
      description: _contentController.text,
    );

    if (validationError != null) {
      Get.snackbar(
        '입력 오류',
        validationError,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      _isPublishing = true;
    });

    try {
      // ===== 🔥 서비스 로직 호출: 가격 파싱 =====
      final price = _sellService.parsePrice(_priceController.text, _isFree);
      // ===========================================

      // ===== 🔥 서비스 로직 호출: 상품 등록 =====
      final success = await _sellService.addProduct(
      // ===========================================
        title: _titleController.text.trim(),
        price: price,
        description: _contentController.text.trim(),
        category: _selectedCategory!,
        location: _locationController.text.trim().isEmpty 
            ? '아리동' 
            : _locationController.text.trim(),
        images: _images,
      );

      if (!mounted) return;

      if (success) {
        Get.snackbar(
          '등록 성공',
          '게시글이 등록되었습니다',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        Get.offAllNamed(AppRoutes.home);
      }
    } catch (e) {
      if (!mounted) return;
      
      Get.snackbar(
        '등록 실패',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPublishing = false;
        });
      }
    }
  }

  // 상태 요약 행 위젯 리스트 생성
  List<Widget> _buildStatusRows() {
    // ===== 🔥 서비스 로직 호출: 입력 상태 정보 생성 =====
    final statusMap = _sellService.getInputStatus(
    // =====================================================
      imagesCount: _images.length,
      title: _titleController.text,
      category: _selectedCategory,
      priceText: _priceController.text,
      isFree: _isFree,
      description: _contentController.text,
      location: _locationController.text,
    );

    return statusMap.entries.map((entry) {
      final data = entry.value as Map<String, dynamic>;
      return _buildStatusRow(
        data['label'] as String,
        data['value'] as String,
        data['isCompleted'] as bool,
      );
    }).toList();
  }

  // 상태 요약 행 위젯
  Widget _buildStatusRow(String label, String value, bool isCompleted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 13,
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  color: isCompleted ? Colors.white : Colors.grey.shade600,
                  fontSize: 13,
                  fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted ? Colors.green : Colors.grey.shade700,
                size: 16,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade900,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.close,
            color: Colors.white,
          ),
          onPressed: _showExitDialog,
        ),
        title: const Text(
          '내 물건 팔기',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 사진 업로드
                  Row(
                    children: [
                      // 사진 추가 버튼
                      GestureDetector(
                        onTap: _addImage,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade800,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.shade700,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt,
                                color: Colors.grey.shade400,
                                size: 32,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_images.length}/10',
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      
                      // 업로드된 사진들
                      Expanded(
                        child: SizedBox(
                          height: 80,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _images.length,
                            separatorBuilder: (context, index) => const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              return Stack(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade800,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.grey.shade700,
                                        width: 1,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Icon(
                                        Icons.image,
                                        color: Colors.grey.shade600,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _removeImage(index),
                                      child: Container(
                                        width: 20,
                                        height: 20,
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // 제목 입력
                  TextField(
                    controller: _titleController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: '글 제목',
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade700),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.orange),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {}); // 상태 업데이트
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // 카테고리 선택
                  GestureDetector(
                    onTap: _selectCategory,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _selectedCategory == null 
                              ? Colors.grey.shade700 
                              : Colors.orange,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedCategory ?? '카테고리 선택',
                            style: TextStyle(
                              color: _selectedCategory == null
                                  ? Colors.grey.shade600
                                  : Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            color: Colors.grey.shade600,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // 가격 입력
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _priceController,
                          enabled: !_isFree,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: TextStyle(
                            color: _isFree ? Colors.grey.shade600 : Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText: '₩ 가격 (선택사항)',
                            hintStyle: TextStyle(color: Colors.grey.shade600),
                            suffixText: _priceController.text.isNotEmpty ? '원' : '',
                            suffixStyle: const TextStyle(color: Colors.white),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey.shade700),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.orange),
                            ),
                            disabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Colors.grey.shade800),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {}); // 상태 업데이트
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        children: [
                          Checkbox(
                            value: _isFree,
                            onChanged: (value) {
                              setState(() {
                                _isFree = value ?? false;
                                if (_isFree) {
                                  _priceController.clear();
                                }
                              });
                            },
                            activeColor: Colors.orange,
                            checkColor: Colors.white,
                            side: BorderSide(color: Colors.grey.shade600),
                          ),
                          const Text(
                            '나눔',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // 게시글 작성 (상품 설명)
                  TextField(
                    controller: _contentController,
                    maxLines: 8,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: '게시글 내용을 작성해주세요.\n(가품 및 판매금지품목은 게시가 제한될 수 있어요.)',
                      hintStyle: TextStyle(color: Colors.grey.shade600),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade700),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.orange),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    onChanged: (value) {
                      setState(() {}); // 상태 업데이트
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // 거래 희망 장소
                  GestureDetector(
                    onTap: _selectLocation,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _locationController.text.isEmpty
                              ? Colors.grey.shade700
                              : Colors.orange,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _locationController.text.isEmpty
                                  ? '거래 희망 장소 (선택사항)'
                                  : _locationController.text,
                              style: TextStyle(
                                color: _locationController.text.isEmpty
                                    ? Colors.grey.shade600
                                    : Colors.white,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            Icons.location_on,
                            color: _locationController.text.isEmpty
                                ? Colors.grey.shade600
                                : Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // 입력 상태 요약
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade800,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '입력 현황',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._buildStatusRows(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // 게시하기 버튼
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.grey.shade900,
              border: Border(
                top: BorderSide(
                  color: Colors.grey.shade800,
                  width: 1,
                ),
              ),
            ),
            child: ElevatedButton(
              onPressed: _isPublishing ? null : _publish,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
                disabledBackgroundColor: Colors.grey,
              ),
              child: _isPublishing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      '게시하기',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
