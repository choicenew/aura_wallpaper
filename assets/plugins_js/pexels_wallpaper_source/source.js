const PLUGIN_ID = 'org.pyromagma.wallpaper.pexels';
const PLUGIN_NAME = 'Pexels Wallpaper Source';
const PLUGIN_VERSION = '1.0.2';
const DEFAULT_BASE_URL = 'https://api.pexels.com/v1';

const DEFAULT_HEADERS = {
  'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
  'accept': 'application/json'
};

function manifest() {
  return {
    id: PLUGIN_ID,
    name: PLUGIN_NAME,
    version: PLUGIN_VERSION,
    description: 'Free stock photos and curated high-resolution wallpapers from Pexels',
    author: 'PyroMagma Team',
    icon: 'https://www.pexels.com/favicon.ico',
    languages: ['en', 'zh'],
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
      hint: 'Pexels API Base'
    },
    {
      key: 'api_key',
      type: 'text',
      label: 'API Key',
      default: '',
      hint: 'Pexels API Key (required for API requests)'
    },
    {
      key: 'orientation',
      type: 'text',
      label: 'Orientation',
      default: 'portrait',
      hint: 'landscape, portrait, square'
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
    { id: 'curated', title: 'Curated Photos' }
  ];
}

async function search(query, page, options) {
  const cfg = (options && options.config) ? options.config : (options || {});
  const baseUrl = (cfg.base_url && String(cfg.base_url) !== '') ? String(cfg.base_url) : DEFAULT_BASE_URL;
  const apiKey = cfg.api_key ? String(cfg.api_key) : '';
  const orientation = cfg.orientation ? String(cfg.orientation) : 'portrait';
  const p = (page != null && page > 0) ? Number(page) : 1;
  const isCurated = (!query || query === '' || query === 'random');

  let url = isCurated
    ? baseUrl + '/curated?page=' + p + '&per_page=30'
    : baseUrl + '/search?page=' + p + '&per_page=30&query=' + encodeURIComponent(query) + '&orientation=' + encodeURIComponent(orientation);

  const headers = Object.assign({}, DEFAULT_HEADERS);
  if (apiKey) {
    headers['Authorization'] = apiKey;
  }

  const res = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: headers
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

  if (status !== 200 || !data || !Array.isArray(data.photos)) {
    return [];
  }

  return data.photos.map((item) => {
    const src = item.src || {};
    return {
      id: String(item.id),
      title: item.alt || 'Pexels Photo',
      type: 'wallpaper',
      contentType: 'wallpaper',
      contentUrl: src.original || src.large2x || '',
      coverUrl: src.large || src.medium || src.original || '',
      thumbUrl: src.medium || src.small || '',
      url: src.original || '',
      thumbnail: src.medium || '',
      creators: { author: item.photographer || 'Pexels Photographer' },
      author: {
        name: item.photographer || 'Pexels Photographer',
        homeUrl: item.photographer_url || 'https://www.pexels.com'
      },
      description: item.alt || '',
      originUrl: item.url || 'https://www.pexels.com',
      width: item.width,
      height: item.height,
      metadata: { avg_color: item.avg_color }
    };
  });
}

async function getDetail(id, options) {
  const cfg = (options && options.config) ? options.config : (options || {});
  const baseUrl = (cfg.base_url && String(cfg.base_url) !== '') ? String(cfg.base_url) : DEFAULT_BASE_URL;
  const apiKey = cfg.api_key ? String(cfg.api_key) : '';
  const headers = Object.assign({}, DEFAULT_HEADERS);
  if (apiKey) {
    headers['Authorization'] = apiKey;
  }

  const res = await pyroNet.request({
    url: baseUrl + '/photos/' + encodeURIComponent(id),
    method: 'GET',
    headers: headers
  });

  const status = res ? (res.status != null ? res.status : res.statusCode) : 0;
  let item = res ? (res.data != null ? res.data : res.body) : null;
  if (typeof item === 'string' && item !== '') {
    try {
      item = JSON.parse(item);
    } catch (_) {
      item = null;
    }
  }

  if (status !== 200 || !item) return null;
  const src = item.src || {};
  return {
    id: String(item.id),
    title: item.alt || 'Pexels Image',
    images: [src.original || ''],
    url: src.original || '',
    author: item.photographer || '',
    authorUrl: item.photographer_url || '',
    description: item.alt || '',
    width: item.width,
    height: item.height
  };
}
