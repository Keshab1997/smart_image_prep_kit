class ImagePrepStrings {
  final String modeAiFastLabel;
  final String modeDocumentBwLabel;
  final String modeHighQualityLabel;
  final String savedBadgePrefix;
  final String estimatedTokensPrefix;

  const ImagePrepStrings({
    this.modeAiFastLabel = 'AI Fast',
    this.modeDocumentBwLabel = 'Crisp B&W Scan',
    this.modeHighQualityLabel = 'HQ Print',
    this.savedBadgePrefix = 'Saved',
    this.estimatedTokensPrefix = 'Est. AI tokens',
  });

  const ImagePrepStrings.bn({
    this.modeAiFastLabel = 'AI ফাস্ট',
    this.modeDocumentBwLabel = 'স্পষ্ট সাদা-কালো স্ক্যান',
    this.modeHighQualityLabel = 'হাই কোয়ালিটি',
    this.savedBadgePrefix = 'কমেছে',
    this.estimatedTokensPrefix = 'আনুমানিক AI টোকেন',
  });
}
