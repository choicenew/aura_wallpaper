// Wallhaven HD Source (QuickJS Plugin)
// Migrated from Hetu Script (wallhaven_wallpaper_source/source.ht)

var PLUGIN_ID = 'org.pyromagma.wallpaper.wallhaven';
var PLUGIN_NAME = 'Wallhaven HD Source';
var PLUGIN_VERSION = '1.0.0';
var PLUGIN_AUTHOR = 'PyroMagma Team';
var PLUGIN_DESCRIPTION = '全球最大二次元与风景高清壁纸库 Wallhaven 衍生插件';
var PLUGIN_ICON = 'https://wallhaven.cc/favicon.ico';

var _defaultHeaders = {
  'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
  'accept': 'application/json'
};

function _extractConfig(options) {
  if (!options || typeof options !== 'object') return {};
  if (options.config && typeof options.config === 'object') return options.config;
  return options;
}

function _buildQueryString(params) {
  var parts = [];
  var keys = Object.keys(params || {});
  for (var i = 0; i < keys.length; i++) {
    var k = keys[i];
    var v = params[k];
    if (v !== undefined && v !== null) {
      parts.push(encodeURIComponent(k) + '=' + encodeURIComponent(String(v)));
    }
  }
  return parts.join('&');
}

function _parseResponseJson(res) {
  if (!res) return null;
  var status = res.statusCode !== undefined ? res.statusCode : res.status;
  if (status !== undefined && status !== 200) return null;
  if (res.data !== undefined && res.data !== null) {
    if (typeof res.data === 'string') {
      try { return JSON.parse(res.data); } catch (_) { return null; }
    }
    return res.data;
  }
  if (res.body !== undefined && res.body !== null) {
    if (typeof res.body === 'string') {
      try { return JSON.parse(res.body); } catch (_) { return null; }
    }
    return res.body;
  }
  return null;
}

function manifest() {
  return {
    id: PLUGIN_ID,
    name: PLUGIN_NAME,
    version: PLUGIN_VERSION,
    description: PLUGIN_DESCRIPTION,
    author: PLUGIN_AUTHOR,
    icon: PLUGIN_ICON,
    languages: ['en'],
    default_language: 'en'
  };
}

function init(context) {
  if (context && context.userAgent) {
    _defaultHeaders['user-agent'] = String(context.userAgent);
  }
}

function getConfigSchema() {
  return [
    {
      key: 'api_key',
      type: 'text',
      label: 'Wallhaven API Key',
      default: '',
      hint: 'Optional: Wallhaven API Key for SFW/NSFW filters'
    },
    {
      key: 'sorting',
      type: 'text',
      label: 'Sorting (toplist / random / date_added)',
      default: 'toplist',
      hint: 'Default sort order'
    },
    {
      key: 'purity',
      type: 'text',
      label: 'Purity (100 / 110 / 111)',
      default: '100',
      hint: '100 (SFW), 110 (Sketchy), 111 (All)'
    }
  ];
}

function getExploreConfig() {
  return [
    { id: 'toplist', title: 'Top Rated Wallpapers' },
    { id: 'random', title: 'Random Discovery' },
    { id: 'date_added', title: 'Latest Releases' },
    { id: 'views', title: 'Most Viewed' }
  ];
}

async function search(query, page, options) {
  var cfg = _extractConfig(options);
  var baseUrl = 'https://wallhaven.cc/api/v1/search';

  var params = {
    page: String(page || 1),
    q: (query === 'random' || query === null || query === undefined) ? '' : String(query)
  };

  if (cfg.api_key !== undefined && cfg.api_key !== null && cfg.api_key !== '') {
    params.apikey = String(cfg.api_key);
  }
  if (cfg.sorting !== undefined && cfg.sorting !== null && cfg.sorting !== '') {
    params.sorting = String(cfg.sorting);
  }
  if (cfg.purity !== undefined && cfg.purity !== null && cfg.purity !== '') {
    params.purity = String(cfg.purity);
  }

  var url = baseUrl + '?' + _buildQueryString(params);
  var res = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: _defaultHeaders
  });

  var map = _parseResponseJson(res);
  if (!map || !Array.isArray(map.data)) return [];

  var data = map.data;
  var results = [];
  for (var i = 0; i < data.length; i++) {
    var item = data[i];

    var uploaderName = 'Wallhaven Creator';
    var uploaderAvatar = '';
    var uploaderHome = 'https://wallhaven.cc';
    if (item.uploader) {
      if (item.uploader.username) {
        uploaderName = item.uploader.username;
        uploaderHome = 'https://wallhaven.cc/user/' + uploaderName;
      }
      if (item.uploader.avatar && item.uploader.avatar['200px']) {
        uploaderAvatar = item.uploader.avatar['200px'];
      }
    }

    var thumbUrl = item.path;
    if (item.thumbs) {
      if (item.thumbs.large) {
        thumbUrl = item.thumbs.large;
      } else if (item.thumbs.original) {
        thumbUrl = item.thumbs.original;
      }
    }

    var itemId = String(item.id);
    results.push({
      id: itemId,
      title: 'Wallhaven ' + itemId,
      type: 'wallpaper',
      contentType: 'wallpaper',
      contentUrl: item.path,
      coverUrl: item.path,
      thumbUrl: thumbUrl,
      url: item.path,
      thumbnail: thumbUrl,
      creators: { author: uploaderName },
      author: {
        id: uploaderName,
        name: uploaderName,
        avatar: uploaderAvatar,
        homeUrl: uploaderHome
      },
      tags: [item.category, item.purity],
      description: 'Resolution: ' + (item.resolution !== undefined && item.resolution !== null ? String(item.resolution) : ''),
      views_count: item.views,
      likes_count: item.favorites,
      publishDate: item.created_at,
      published_at: item.created_at,
      originUrl: item.url
    });
  }
  return results;
}

async function explore(category, page, options) {
  var srcCfg = _extractConfig(options);
  var cfg = {};
  var keys = Object.keys(srcCfg);
  for (var i = 0; i < keys.length; i++) {
    cfg[keys[i]] = srcCfg[keys[i]];
  }
  cfg.sorting = category;
  return await search('', page, { config: cfg });
}

async function getDetail(id, options) {
  var url = 'https://wallhaven.cc/api/v1/w/' + encodeURIComponent(String(id));
  var res = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: _defaultHeaders
  });

  var map = _parseResponseJson(res);
  if (!map || !map.data) return null;
  var item = map.data;

  var uploaderName = 'Wallhaven Creator';
  var uploaderAvatar = '';
  if (item.uploader) {
    if (item.uploader.username) uploaderName = item.uploader.username;
    if (item.uploader.avatar && item.uploader.avatar['200px']) {
      uploaderAvatar = item.uploader.avatar['200px'];
    }
  }

  var tags = [];
  if (Array.isArray(item.tags)) {
    for (var i = 0; i < item.tags.length; i++) {
      var t = item.tags[i];
      if (t && t.name) tags.push(t.name);
    }
  }

  var itemId = String(item.id);
  return {
    id: itemId,
    title: 'Wallhaven ' + itemId,
    url: item.path,
    thumbnail: item.path,
    author: {
      name: uploaderName,
      avatar: uploaderAvatar
    },
    tags: tags,
    images: [item.path],
    views_count: item.views,
    likes_count: item.favorites,
    published_at: item.created_at,
    contentType: 'wallpaper'
  };
}

if (typeof globalThis !== 'undefined') {
  globalThis.manifest = manifest;
  globalThis.init = init;
  globalThis.getConfigSchema = getConfigSchema;
  globalThis.getExploreConfig = getExploreConfig;
  globalThis.search = search;
  globalThis.explore = explore;
  globalThis.getDetail = getDetail;
}
