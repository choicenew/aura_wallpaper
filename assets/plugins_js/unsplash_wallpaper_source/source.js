const PLUGIN_ID = 'org.pyromagma.wallpaper.unsplash';
const PLUGIN_NAME = 'Unsplash HD Source';
const PLUGIN_VERSION = '1.0.0';
const BASE_URL = 'https://api.unsplash.com';

const DEFAULT_HEADERS = {
  'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
};

function manifest() {
  return {
    id: PLUGIN_ID,
    name: PLUGIN_NAME,
    version: PLUGIN_VERSION,
    description: 'Unsplash 艺术与高画质摄影海报/壁纸插件',
    author: 'PyroMagma Team',
    icon: 'https://unsplash.com/favicon.ico',
    languages: ['en'],
    default_language: 'en'
  };
}

function init(context) {}

function getConfigSchema() {
  return [
    {
      key: 'api_key',
      type: 'text',
      label: 'Access Key (Client ID)',
      default: 'yTBcYNAtnRHbrYMn2p4DrBiqzOAfdH9nyexQQtJWO-E',
      hint: 'Unsplash Access Key'
    },
    {
      key: 'orientation',
      type: 'text',
      label: 'Orientation (portrait / landscape)',
      default: 'portrait',
      hint: 'landscape, portrait, squarish'
    }
  ];
}

function getExploreConfig() {
  return [
    { id: 'nature', title: 'Nature & Landscapes' },
    { id: 'architecture', title: 'Architecture' },
    { id: 'wallpapers', title: 'Wallpapers' },
    { id: 'travel', title: 'Travel' }
  ];
}

function parseJsonBody(response) {
  let body = response ? (response.data != null ? response.data : response.body) : null;
  if (typeof body === 'string' && body !== '') {
    try {
      body = JSON.parse(body);
    } catch (_) {
      body = null;
    }
  }
  return body;
}

async function search(query, page, options) {
  let accessKey = 'yTBcYNAtnRHbrYMn2p4DrBiqzOAfdH9nyexQQtJWO-E';
  let orientation = 'portrait';

  const cfg = (options && options.config) ? options.config : (options || {});
  if (cfg.api_key != null && String(cfg.api_key) !== '') accessKey = String(cfg.api_key);
  if (cfg.orientation != null && String(cfg.orientation) !== '') orientation = String(cfg.orientation);

  const p = (page != null && page > 0) ? Number(page) : 1;
  const isRandom = query == null || String(query) === '' || String(query) === 'random';
  const endpoint = isRandom ? '/photos/random' : '/search/photos';

  const params = {
    client_id: accessKey,
    page: String(p),
    per_page: '30',
    content_filter: 'low',
    orientation: orientation
  };
  if (isRandom) {
    params.count = '30';
  } else {
    params.query = String(query);
  }

  const qs = Object.keys(params).map(function (k) {
    return encodeURIComponent(k) + '=' + encodeURIComponent(params[k]);
  }).join('&');
  const url = BASE_URL + endpoint + '?' + qs;

  const res = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: DEFAULT_HEADERS
  });

  const status = res ? (res.status != null ? res.status : res.statusCode) : 0;
  const data = parseJsonBody(res);
  if (status !== 200 || data == null) {
    return [];
  }

  let list = [];
  if (Array.isArray(data)) {
    list = data;
  } else if (typeof data === 'object' && Array.isArray(data.results)) {
    list = data.results;
  }

  const results = [];
  for (let i = 0; i < list.length; i++) {
    const item = list[i] || {};
    const urls = item.urls;
    if (!urls) continue;

    let userName = 'Unsplash Creator';
    let userAvatar = '';
    let userUrl = 'https://unsplash.com';
    if (item.user) {
      if (item.user.name != null) userName = String(item.user.name);
      if (item.user.profile_image && item.user.profile_image.medium != null) {
        userAvatar = String(item.user.profile_image.medium);
      }
      if (item.user.links && item.user.links.html != null) {
        userUrl = String(item.user.links.html);
      }
    }

    let titleStr = 'Unsplash Image';
    if (item.description != null && String(item.description) !== '') {
      titleStr = String(item.description);
    } else if (item.alt_description != null && String(item.alt_description) !== '') {
      titleStr = String(item.alt_description);
    }

    const fullUrl = urls.raw != null ? (String(urls.raw) + '&w=2160&fmt=webp') : (urls.full != null ? urls.full : urls.small);
    const thumb = urls.small != null ? urls.small : urls.thumb;

    results.push({
      id: String(item.id),
      title: titleStr,
      type: 'wallpaper',
      contentType: 'wallpaper',
      contentUrl: fullUrl,
      coverUrl: fullUrl,
      thumbUrl: thumb,
      url: fullUrl,
      thumbnail: thumb,
      creators: { author: userName },
      author: {
        id: userName,
        name: userName,
        avatar: userAvatar,
        homeUrl: userUrl,
        stats: {
          worksCount: 24,
          downloadsCount: 8600,
          followersCount: 1200
        }
      },
      likes_count: item.likes,
      publishDate: item.created_at,
      published_at: item.created_at,
      originUrl: item.links ? item.links.html : ''
    });
  }
  return results;
}

async function explore(filterId, page, options) {
  return await search(filterId, page, options);
}

async function getDetail(id, options) {
  const cfg = (options && options.config) ? options.config : (options || {});
  let accessKey = 'yTBcYNAtnRHbrYMn2p4DrBiqzOAfdH9nyexQQtJWO-E';
  if (cfg.api_key != null && String(cfg.api_key) !== '') accessKey = String(cfg.api_key);

  const url = BASE_URL + '/photos/' + encodeURIComponent(String(id)) + '?client_id=' + encodeURIComponent(accessKey);
  const res = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: DEFAULT_HEADERS
  });

  const status = res ? (res.status != null ? res.status : res.statusCode) : 0;
  const item = parseJsonBody(res);
  if (status !== 200 || !item) return null;

  const urls = item.urls;
  if (!urls) return null;

  let userName = 'Unsplash Creator';
  let userAvatar = '';
  if (item.user) {
    if (item.user.name != null) userName = String(item.user.name);
    if (item.user.profile_image && item.user.profile_image.medium != null) {
      userAvatar = String(item.user.profile_image.medium);
    }
  }

  const fullUrl = urls.raw != null ? (String(urls.raw) + '&w=2160&fmt=webp') : urls.full;
  return {
    id: String(item.id),
    title: item.description != null ? item.description : (item.alt_description != null ? item.alt_description : 'Unsplash Image'),
    images: [fullUrl],
    url: fullUrl,
    author: {
      name: userName,
      avatar: userAvatar
    },
    likes_count: item.likes,
    downloads_count: item.downloads,
    views_count: item.views,
    contentType: 'wallpaper',
    published_at: item.created_at
  };
}

globalThis.manifest = manifest;
globalThis.init = init;
globalThis.getConfigSchema = getConfigSchema;
globalThis.getExploreConfig = getExploreConfig;
globalThis.search = search;
globalThis.explore = explore;
globalThis.getDetail = getDetail;
