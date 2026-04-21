class DemoGalleryItem {
  final String id;
  final String title;
  final String category;
  final String imageUrl;

  const DemoGalleryItem({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
  });
}

const demoGalleryItems = <DemoGalleryItem>[
  DemoGalleryItem(
    id: 'wedding_1',
    title: 'Wedding Vows',
    category: 'Wedding',
    imageUrl: 'https://loremflickr.com/720/1080/wedding?lock=101',
  ),
  DemoGalleryItem(
    id: 'wedding_2',
    title: 'First Dance',
    category: 'Wedding',
    imageUrl: 'https://loremflickr.com/720/1080/bridal,couple?lock=102',
  ),
  DemoGalleryItem(
    id: 'trip_1',
    title: 'Road Trip View',
    category: 'Trip',
    imageUrl: 'https://loremflickr.com/720/1080/roadtrip,mountains?lock=103',
  ),
  DemoGalleryItem(
    id: 'trip_2',
    title: 'City Weekend',
    category: 'Trip',
    imageUrl: 'https://loremflickr.com/720/1080/citytrip,travel?lock=104',
  ),
  DemoGalleryItem(
    id: 'travel_1',
    title: 'Beach Sunset',
    category: 'Travel',
    imageUrl: 'https://loremflickr.com/720/1080/travel,beach?lock=105',
  ),
  DemoGalleryItem(
    id: 'travel_2',
    title: 'Adventure Trail',
    category: 'Travel',
    imageUrl: 'https://loremflickr.com/720/1080/adventure,travel?lock=106',
  ),
];
