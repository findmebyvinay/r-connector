// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:r_connector/features/dashbord/domain/model/pdf_model.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';


typedef OnRectSelected= void Function(PdfRectangle);

class PdfMarkerOverlay extends StatefulWidget {
  final Uint8List pdfData;
  final int currentPage;
  final OnRectSelected? onSelected;
  const PdfMarkerOverlay({
    super.key,
    required this.pdfData,
    required this.currentPage,
    required this.onSelected,
  });

  @override
  State<PdfMarkerOverlay> createState() => _PdfMarkerOverlayState();
}

class _PdfMarkerOverlayState extends State<PdfMarkerOverlay> {
  Offset? _start;
  Offset? _end;
  Rect? _pdfVisibleRect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context,constraints){
      final widgetSize= Size(constraints.maxWidth, constraints.maxHeight);
      _calculatePdfVisibleRect(widgetSize);
      return Listener(
       behavior: HitTestBehavior.translucent,
       onPointerDown: (e){
        if(_isInsidePdf(e.localPosition)){
          _start=e.localPosition;
        }
       },
       onPointerMove: (e){
        if(_start!=null){
          if(_isInsidePdf(e.localPosition)){
            setState(() => _end=e.localPosition,);
          }
          
        }
       },
       onPointerUp: (_){
        if(_start!=null&& _end!=null){
          _capture(widgetSize);
        }
        else{
          setState(() {
            _start=null;
            _end=null;
          });
        }
       },
       child: CustomPaint(
        painter: _RectPainter(_start, _end,_pdfVisibleRect),
        child: const SizedBox.expand(),
       ),   
      );

    });
  }

bool _isInsidePdf(Offset point){
  if(_pdfVisibleRect==null) return false;
  return _pdfVisibleRect!.contains(point);
}
void _calculatePdfVisibleRect(Size widgetSize){
  final doc= PdfDocument(inputBytes: widget.pdfData);
  final pageIndex=widget.currentPage-1;
  if(pageIndex >=0 && pageIndex<doc.pages.count){
    final page= doc.pages[pageIndex];
    final pdfSize=Size(page.size.width, page.size.height);
    final scale= _calculateScale(widgetSize, pdfSize);
    _pdfVisibleRect=_getVisibilityPdfRect(widgetSize, pdfSize, scale);
  } 
  doc.dispose();
}
Future<void> _capture(Size widgetSize) async {
    if (_start == null || _end == null) return;

    final document= PdfDocument(inputBytes: widget.pdfData);

    final pageIndex = widget.currentPage - 1;   

    if (pageIndex < 0 || pageIndex >= document.pages.count) {
       document.dispose();
      return;
    }

    //  Grab the page object from the list
    final page = document.pages[pageIndex];
    final pdfSize = Size(page.size.width, page.size.height);

     //calculate visible pdf area 
    final scale= _calculateScale(widgetSize, pdfSize);
    final visiblePdfRect=_getVisibilityPdfRect(widgetSize, pdfSize, scale);
    

    //cilp start/end to visible area
    final clippedStart= _clipToRect(_start!, visiblePdfRect );
    final clippedEnd=_clipToRect(_end!, visiblePdfRect);

    final left= clippedStart.dx<clippedEnd.dx?clippedStart.dx: clippedEnd.dx;
    final top= clippedStart.dy<clippedEnd.dy?clippedStart.dy:clippedEnd.dy;

    final w= (clippedEnd.dx-clippedStart.dx).abs();
    final h=(clippedEnd.dy-clippedStart.dy).abs();

    const minSize=5.0;
    if(w<minSize || h<minSize){
      document.dispose();
      setState(() {
        _start=null;
        _end=null;
      });
    }
   final scaleX = pdfSize.width / visiblePdfRect.width;
    final scaleY = pdfSize.height / visiblePdfRect.height;

    final rect = PdfRectangle(
      page: widget.currentPage,
      x: (left - visiblePdfRect.left) * scaleX,
      y: (top - visiblePdfRect.top) * scaleY,
      width: w * scaleX,
      height: h * scaleY,
    );

    // 4. Clean-up
    document.dispose();

    widget.onSelected?.call(rect);
    setState((){
      _start=_end=null;
    });
  }

double _calculateScale(Size widgetSize, Size pdfSize){
  final scaleX= widgetSize.width/pdfSize.width;
  final scaleY= widgetSize.height/pdfSize.height;
  return scaleX<scaleY? scaleX:scaleY;
}

Rect _getVisibilityPdfRect(Size widgetSize, Size pdfSize, double scale){
  final scaledWidth= pdfSize.width*scale;
  final scaledHeight= pdfSize.height * scale;
  final left=(widgetSize.width-scaledWidth)/2;
  final top=(widgetSize.height-scaledHeight)/2;

  return Rect.fromLTWH(left, top, scaledWidth, scaledHeight);

}
Offset _clipToRect(Offset point,Rect rect){
  final x= point.dx.clamp(rect.left, rect.right);
  final y= point.dy.clamp(rect.top,rect.bottom);
  return  Offset(x, y);
}
}
class _RectPainter extends CustomPainter {
    final Offset? start;
    final Offset? end;
    final Rect? pdfVisibleRect;
  const _RectPainter(
    this.start,
    this.end,
    this.pdfVisibleRect,
  );
  @override
  void paint(Canvas canvas, Size size){
    if(pdfVisibleRect!=null){
      final boundary= Paint()
      ..color=Colors.grey.withValues(alpha: 0.3)
      ..style=PaintingStyle.stroke
      ..strokeWidth=1.0;
      canvas.drawRect(pdfVisibleRect!, boundary);
    }
    if(start== null || end == null) return;
    final rect= Rect.fromPoints(start!, end!);
    final fill = Paint() 
    ..color= Colors.blue.withValues(alpha: 0.3)
    ..style= PaintingStyle.fill;

    final stroke= Paint()
    ..color= Colors.blue..strokeWidth=2.5..style=PaintingStyle.stroke;

    canvas.drawRect(rect, fill);
    canvas.drawRect(rect,stroke);

  }
  @override
  bool shouldRepaint(covariant _RectPainter old)=> true;
  }
 