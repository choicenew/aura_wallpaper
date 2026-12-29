const PLUGIN_ID = 'org.pyromagma.wallpaper.pixabay';
const PLUGIN_NAME = 'Pixabay Wallpaper Source';
const PLUGIN_VERSION = '1.0.3';
const DEFAULT_BASE_URL = 'https://pixabay.com/api/';

const DEFAULT_HEADERS = {
  'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
  'accept': 'application/json, text/plain, */*'
};

function manifest() {
  return {
    id: PLUGIN_ID,
    name: PLUGIN_NAME,
    version: PLUGIN_VERSION,
    description: 'Stunning free images and high-resolution wallpapers from Pixabay',
    author: 'PyroMagma Team',
    icon: 'https://pixabay.com/favicon.ico',
    languages: ['en', 'zh', 'ja'],
    default_language: 'en'
  };
}

function init(context) {}

function getConfigSchema() {
  return [
    {
      key: 'base_url',
      type: 'text',
      label: 'API Base URL',
      default: DEFAULT_BASE_URL,
      hint: 'Pixabay API Base'
    },
    {
      key: 'api_key',
      type: 'text',
      label: 'API Key',
      default: '',
      hint: 'Pixabay API Key (required for API requests)'
    },
    {
      key: 'orientation',
      type: 'text',
      label: 'Orientation',
      default: 'vertical',
      hint: 'all, horizontal, vertical'
    },
    {
      key: 'lang',
      type: 'text',
      label: 'Language',
      default: 'zh',
      hint: 'zh, en, ja...'
    },
    {
      key: 'is_nsfw',
      type: 'bool',
      label: 'Show NSFW',
      default: false
    },
    {
      key: 'max_preload',
      type: 'number',
      label: 'Max Preload Batches',
      default: 3
    }
  ];
}

function getExploreConfig() {
  return [
    { id: 'latest', title: 'Latest Photos' }
  ];
}

async function search(query, page, options) {
  const cfg = (options && options.config) ? options.config : (options || {});
  const baseUrl = (cfg.base_url && String(cfg.base_url) !== '') ? String(cfg.base_url) : DEFAULT_BASE_URL;
  const apiKey = cfg.api_key ? String(cfg.api_key) : '';
  const orientation = cfg.orientation ? String(cfg.orientation) : 'vertical';
  const lang = cfg.lang ? String(cfg.lang) : 'zh';
  const safesearch = cfg.is_nsfw === true ? 'false' : 'true';
  const p = (page != null && page > 0) ? Number(page) : 1;
  const q = (!query || query === 'random') ? '' : query;

  const url = baseUrl
    + '?key=' + encodeURIComponent(apiKey)
    + '&q=' + encodeURIComponent(q)
    + '&image_type=photo'
    + '&orientation=' + encodeURIComponent(orientation)
    + '&per_page=30'
    + '&page=' + p
    + '&safesearch=' + safesearch
    + '&lang=' + encodeURIComponent(lang);

  const res = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: DEFAULT_HEADERS
  });

  const status = res ? (res.status != null ? res.status : res.statusCode) : 0;
  let data = res ? (res.data != null ? res.data : res.body) : null;
  if (typeof data === 'string' && data !== '') {
    try {
      data = JSON.parse(data);
    } catch (_) {
      data = null;
    }
  }

  if (status !== 200 || !data || !Array.isArray(data.hits)) {
    return [];
  }

  return data.hits.map((item) => ({
    id: String(item.id),
    title: 'Pixabay ' + String(item.id),
    type: 'wallpaper',
    contentType: 'wallpaper',
    contentUrl: item.largeImageURL || '',
    coverUrl: item.webformatURL || item.largeImageURL || '',
    thumbUrl: item.webformatURL || '',
    url: item.largeImageURL || '',
    thumbnail: item.webformatURL || '',
    tags: item.tags ? String(item.tags).split(', ') : [],
    creators: { author: item.user || 'Pixabay User' },
    author: {
      name: item.user || 'Pixabay User',
      avatar: item.userImageURL || '',
      homeUrl: 'https://pixabay.com/users/' + (item.user || '') + '-' + String(item.user_id || '') + '/'
    },
    views_count: item.views,
    likes_count: item.likes,
    downloads_count: item.downloads,
    originUrl: item.pageURL || 'https://pixabay.com'
  }));
}

async function getDetail(id, options) {
  const cfg = (options && options.config) ? options.config : (options || {});
  const baseUrl = (cfg.base_url && String(cfg.base_url) !== '') ? String(cfg.base_url) : DEFAULT_BASE_URL;
  const apiKey = cfg.api_key ? String(cfg.api_key) : '';
  const url = baseUrl + '?key=' + encodeURIComponent(apiKey) + '&id=' + encodeURIComponent(id);

  const res = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: DEFAULT_HEADERS
  });

  const status = res ? (res.status != null ? res.status : res.statusCode) : 0;
  let data = res ? (res.data != null ? res.data : res.body) : null;
  if (typeof data === 'string' && data !== '') {
    try {
      data = JSON.parse(data);
    } catch (_) {
      data = null;
    }
  }

  if (status !== 200 || !data || !Array.isArray(data.hits) || data.hits.length === 0) {
    return null;
  }

  const item = data.hits[0];
  return {
    id: String(item.id),
    title: 'Pixabay Image',
    images: [item.largeImageURL || ''],
    url: item.largeImageURL || '',
    author: item.user || '',
    authorAvatar: item.userImageURL || '',
    tags: item.tags ? String(item.tags).split(', ') : [],
    likes_count: item.likes,
    views_count: item.views
  };
}
