
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/themes.dart';

class VideoContainer extends StatefulWidget {
  const VideoContainer({
    Key? key,
    required this.width,
    this.isDialog = false,
    this.isVideo = false,
    this.time,
    this.videoLink,
    this.imageLink,
    this.onTap,
    this.chewieController,
    this.bookmark = false,
    this.loading = false,
  }) : super(key: key);

  final double width;
  final bool isDialog;
  final bool isVideo;
  final String? time; // optional
  final String? videoLink; // optional
  final String? imageLink;
  final VoidCallback? onTap; // optional
  final ChewieController? chewieController; // optional
  final bool bookmark;
  final bool loading;

  @override
  _VideoContainerState createState() => _VideoContainerState();
}

class _VideoContainerState extends State<VideoContainer> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double fraction = widget.isDialog ? 0.6 : 0.7;
    return Container(
      width: widget.isVideo ? widget.width * 0.75 : widget.width * fraction,
      height:
          widget.isVideo ? widget.width * 0.48 + 49 : (widget.width * 0.7) / 2,
      child: Stack(
        children: [
          // adding bookmarks

          // widget.isVideo
          //     ? widget.chewieController != null &&
          //             widget.chewieController.videoPlayerController.value
          //                 .isInitialized
          //         ? Align(
          //             alignment: Alignment.bottomCenter,
          //             child: GestureDetector(
          //               child: Container(
          //                 width: widget.width * 0.75,
          //                 height: 90,
          //                 padding: const EdgeInsets.only(top: 41),
          //                 decoration: BoxDecoration(
          //                   color: Color(0xFFFFF5EB).withOpacity(0.67),
          //                   borderRadius: BorderRadius.circular(15),
          //                 ),
          //                 child: Center(
          //                   child: widget.loading
          //                       ? CircularProgressIndicator()
          //                       : Row(
          //                           mainAxisAlignment: MainAxisAlignment.center,
          //                           children: [
          //                             Icon(
          //                               widget.bookmark
          //                                   ? Icons.bookmark
          //                                   : Icons.bookmark_border,
          //                               size: 30,
          //                               color: Color(0xFFFD8C25),
          //                             ),
          //                             SizedBox(
          //                               width: 10,
          //                             ),
          //                             Material(
          //                               child: Text("Gem workout",
          //                                   style: AppTheme.orangeTagTS),
          //                             ),
          //                           ],
          //                         ),
          //                 ),
          //               ),
          //               onTap: widget.onTap,
          //             ),
          //           )
          //         : Container()
          //     : Container(),
          Container(
            width:
                widget.isVideo ? widget.width * 0.75 : widget.width * fraction,
            height:
                widget.isVideo ? widget.width * 0.5 : (widget.width * 0.7) / 2,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: widget.isVideo ? widget.width * 0.75 : widget.width * fraction,
                  height: widget.isVideo ? widget.width * 0.5 : (widget.width * 0.7) / 2,
                  decoration: !widget.isVideo
                      ? BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: widget.imageLink != null
                          ? NetworkImage(widget.imageLink!) // 🔹 use imageLink
                          : const AssetImage("assets/images/videoImage.png") as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  )
                      : BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: widget.isVideo
                      ? widget.chewieController != null &&
                      widget.chewieController!.videoPlayerController.value.isInitialized
                      ? Chewie(controller: widget.chewieController!)
                      : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(height: 20),
                      Text('Loading ...'),
                    ],
                  )
                      : Container(),
                ),
                // Align(
                //   alignment: Alignment.bottomRight,
                //   child: Column(
                //     mainAxisAlignment: MainAxisAlignment.center,
                //     children: [
                //       widget.isVideo
                //           ? SizedBox(
                //               height: 10,
                //             )
                //           : Container(),
                //       Container(
                //         width: 35,
                //         height: 35,
                //         decoration: BoxDecoration(
                //           borderRadius: BorderRadius.circular(50),
                //           color: AppTheme.mainOrange,
                //         ),
                //         child: Center(
                //           child: Padding(
                //             padding: const EdgeInsets.only(left: 5),
                //             child: SvgPicture.asset(
                //               "assets/images/playButton.svg",
                //               height: 20,
                //             ),
                //           ),
                //         ),
                //       ),
                //       widget.isVideo
                //           ? SizedBox(
                //               height: 10,
                //             )
                //           : Container(),
                //       widget.isVideo
                //           ? Text(widget.time, style: AppTheme.orangeNumberTagTS)
                //           : Container(),
                //     ],
                //   ),
                // ),
                !widget.isVideo
                    ? Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: 35,
                          height: 35,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: AppTheme.mainOrange,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 5),
                              child: SvgPicture.asset(
                                "assets/images/playButton.svg",
                                height: 20,
                              ),
                            ),
                          ),
                        ),
                      )
                    : Container(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
