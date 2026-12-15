import 'package:flutter/material.dart';

class DestinationImage extends StatefulWidget {
  final List<String> images;

  const DestinationImage({
    super.key,
    required this.images,
  });
  @override
  State<DestinationImage> createState() => _DestinationImageState();
}

class _DestinationImageState extends State<DestinationImage> {
  int selectedIndex = 0;
  @override
  Widget build(BuildContext context){
    if (widget.images.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            widget.images[selectedIndex],
            height:220,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height:10),

        SizedBox(
          height: 65,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.images.length,
            separatorBuilder: (_,_) => const SizedBox(width:10),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                child: Container(
                  width: 75,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selectedIndex == index
                        ? const Color(0xFF174A6E)
                        : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      widget.images[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}