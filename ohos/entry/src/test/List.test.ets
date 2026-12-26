import contentLayoutTest from './ContentLayout.test';
import themePresetTest from './ThemePreset.test';
import comicPaginationTest from './ComicPagination.test';
import translationsTest from './Translations.test';
import arrayDataSourceTest from './ArrayDataSource.test';
import jmCryptoTest from './JmCrypto.test';

export default function testsuite() {
  contentLayoutTest();
  themePresetTest();
  comicPaginationTest();
  translationsTest();
  arrayDataSourceTest();
  jmCryptoTest();
}
