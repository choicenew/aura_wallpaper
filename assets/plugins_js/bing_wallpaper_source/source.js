const PLUGIN_ID = 'org.pyromagma.wallpaper.bing';
const PLUGIN_NAME = 'Bing Daily Wallpaper Source';
const PLUGIN_VERSION = '1.0.0';
const BASE_URL = 'https://cn.bing.com';

const DEFAULT_HEADERS = {
  'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
  'accept': 'application/json'
};

function manifest() {
  return {
    id: PLUGIN_ID,
    name: PLUGIN_NAME,
    version: PLUGIN_VERSION,
    description: '必应每日高清壁纸数据源，支持按日期探索与高清大图预览',
    author: 'PyroMagma Team',
    icon: 'https://cn.bing.com/favicon.ico',
    languages: ['en', 'zh'],
    default_language: 'zh'
  };
}

function init(context) {}

function getConfigSchema() {
  return [
    {
      key: 'mkt',
      type: 'text',
      label: 'Market (zh-CN / en-US / ja-JP)',
      default: 'zh-CN',
      hint: 'Market code for Bing Daily Images'
    },
    {
      key: 'resolution',
      type: 'text',
      label: 'Resolution (UHD / 1920x1080)',
      default: 'UHD',
      hint: 'Image resolution'
    }
  ];
}

function getExploreConfig() {
  return [
    { id: 'daily', title: 'Bing Daily Wallpapers' },
    { id: 'archive', title: 'Historical Archives' }
  ];
}

async function search(query, page, options) {
  const p = (page != null && page > 0) ? Number(page) : 1;
  if (p > 1) return [];

  const cfg = (options && options.config) ? options.config : (options || {});
  let mkt = 'zh-CN';
  let resolution = 'UHD';
  if (cfg.mkt != null && String(cfg.mkt) !== '') mkt = String(cfg.mkt);
  if (cfg.resolution != null && String(cfg.resolution) !== '') resolution = String(cfg.resolution);

  const url = BASE_URL + '/HPImageArchive.aspx?format=js&idx=0&n=8&mkt=' + encodeURIComponent(mkt);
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

  if (status === 200 && data && Array.isArray(data.images)) {
    const images = data.images;
    const results = [];
    for (let i = 0; i < images.length; i++) {
      const item = images[i] || {};
      const host = BASE_URL;
      const urlBase = item.urlbase != null ? String(item.urlbase) : '';
      const fullUrl = host + urlBase + '_' + resolution + '.jpg';
      const thumbUrl = host + (item.url != null ? String(item.url) : '');

      let titleStr = 'Bing Daily Wallpaper';
      if (item.copyright != null) titleStr = String(item.copyright);
      if (item.title != null && String(item.title) !== '') titleStr = String(item.title);

      results.push({
        id: item.hsh != null ? String(item.hsh) : String(i),
        title: titleStr,
        type: 'wallpaper',
        contentType: 'wallpaper',
        contentUrl: fullUrl,
        coverUrl: fullUrl,
        thumbUrl: thumbUrl,
        url: fullUrl,
        thumbnail: thumbUrl,
        creators: { author: 'Microsoft Bing' },
        author: {
          id: 'microsoft_bing',
          name: 'Microsoft Bing',
          avatar: 'https://cn.bing.com/favicon.ico',
          bio: 'Official Bing Wallpaper Team',
          homeUrl: 'https://bing.com',
          stats: {
            worksCount: 365,
            downloadsCount: 12800,
            followersCount: 9500
          }
        },
        originUrl: item.copyrightlink != null ? String(item.copyrightlink) : 'https://bing.com',
        tags: ['Bing', 'Nature', 'Daily'],
        category: 'Bing Daily',
        publishDate: item.startdate,
        published: item.startdate
      });
    }
    return results;
  }
  return [];
}

async function explore(filterId, page, options) {
  return await search('', page, options);
}

async function getDetail(id, options) {
  return null;
}

globalThis.manifest = manifest;
globalThis.init = init;
globalThis.getConfigSchema = getConfigSchema;
globalThis.getExploreConfig = getExploreConfig;
globalThis.search = search;
globalThis.explore = explore;
globalThis.getDetail = getDetail;
