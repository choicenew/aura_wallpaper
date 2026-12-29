const PLUGIN_ID = 'community.source.pixiv_sf';
const PLUGIN_NAME = 'Pixiv App (SF)';
const PLUGIN_VERSION = '3.0.7';

const DEFAULT_USER_AGENT = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
const APP_USER_AGENT = 'PixivAndroidApp/6.158.0 (Android 11.0; Pixel 5)';

const CLIENT_ID = 'MOBrBDS8blbauoSck0ZfDbtuzpyT';
const CLIENT_SECRET = 'lsACyCD94FhDUtGTXi3QzcFE2uU1hqtDaKeqrdwj';
const HASH_SALT = '28c1fdd170a5204386cb1313c7077b34f83e4aaf4aa829ce78c231e05b0bae2c';
const PKCE_VERIFIER = 'aura_wallpaper_fixed_verifier_2026_updated_v2';
const PKCE_CHALLENGE = 'q0wIiPierLHpqMMgBG75Q7cMYaMaGaKNVqbiINvm-_w';

const isCN = false;
const IP_MAP = {
  'i.pximg.net': '210.140.92.144',
  's.pximg.net': '210.140.92.143',
  'app-api.pixiv.net': '210.140.139.155',
  'oauth.secure.pixiv.net': '210.140.139.155'
};

let _accessToken = '';
let _refreshToken = '';

function manifest() {
  return {
    id: PLUGIN_ID,
    name: PLUGIN_NAME,
    version: PLUGIN_VERSION,
    description: 'Pixiv App API (PKCE + CN Direct) - Single File',
    author: 'Community',
    icon: 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7e/Pixiv_Icon.svg/330px-Pixiv_Icon.svg.png',
    languages: ['en', 'ja', 'zh-CN'],
    default_language: 'en'
  };
}

function init(context) {}

function getConfigSchema() {
  const loginUrl = 'https://app-api.pixiv.net/web/v1/login?code_challenge=' + PKCE_CHALLENGE + '&code_challenge_method=S256&client=pixiv-android';
  return [
    {
      key: 'headers',
      type: 'hidden',
      default: {
        'user-agent': DEFAULT_USER_AGENT
      }
    },
    {
      key: 'refresh_token',
      type: 'text',
      label: 'Refresh Token / Auth Code',
      default: '',
      hint: "Paste Refresh Token OR the 'code' from Login callback."
    },
    {
      key: 'is_nsfw',
      type: 'bool',
      label: 'Show R-18',
      default: false
    },
    {
      key: 'login_url',
      type: 'login_button',
      default: loginUrl
    },
    {
      key: 'auth_interception',
      type: 'hidden',
      default: {
        scheme: 'pixiv',
        pattern: 'code=([a-zA-Z0-9_\\-]+)',
        target: 1,
        mode: 'param',
        target_key: 'refresh_token'
      }
    },
    {
      key: 'max_preload',
      type: 'number',
      label: 'Max Preload Batches',
      default: 3
    }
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

async function _getAuthHeaders() {
  const iso = new Date().toISOString();
  let hash = await pyroCrypto.md5(iso + HASH_SALT);
  if (Array.isArray(hash) || (typeof Uint8Array !== 'undefined' && hash instanceof Uint8Array)) {
    hash = Array.from(hash, function (b) {
      return b.toString(16).padStart(2, '0');
    }).join('');
  }

  const headers = {
    'User-Agent': APP_USER_AGENT,
    'App-OS': 'android',
    'App-OS-Version': '11.0',
    'App-Version': '6.158.0',
    'Accept-Language': 'zh_CN',
    'App-Accept-Language': 'zh-hans',
    'X-Client-Time': iso,
    'X-Client-Hash': String(hash)
  };
  if (_accessToken !== '') {
    headers['Authorization'] = 'Bearer ' + _accessToken;
  }
  return headers;
}

async function _tryRefreshToken(token, config) {
  let url = 'https://oauth.secure.pixiv.net/auth/token';
  if (isCN) url = url.replace('oauth.secure.pixiv.net', IP_MAP['oauth.secure.pixiv.net']);

  const headers = await _getAuthHeaders();
  if (isCN) headers['Host'] = 'oauth.secure.pixiv.net';
  headers['Content-Type'] = 'application/x-www-form-urlencoded';

  const data = 'client_id=' + CLIENT_ID +
    '&client_secret=' + CLIENT_SECRET +
    '&grant_type=refresh_token' +
    '&refresh_token=' + encodeURIComponent(token) +
    '&include_policy=true';

  const res = await pyroNet.request({
    url: url,
    method: 'POST',
    headers: headers,
    body: data
  });

  const status = res ? (res.status != null ? res.status : res.statusCode) : 0;
  if (status === 200) {
    const body = parseJsonBody(res) || {};
    _accessToken = body.access_token || '';
    _refreshToken = body.refresh_token || '';
    if (config) config.refresh_token = _refreshToken;
    if (_refreshToken) {
      await pyroStorage.set('pixiv_refresh_token', _refreshToken);
    }
    return true;
  }
  return false;
}

async function _tryAuthCode(code, config) {
  let url = 'https://oauth.secure.pixiv.net/auth/token';
  if (isCN) url = url.replace('oauth.secure.pixiv.net', IP_MAP['oauth.secure.pixiv.net']);

  const headers = await _getAuthHeaders();
  if (isCN) headers['Host'] = 'oauth.secure.pixiv.net';
  headers['Content-Type'] = 'application/x-www-form-urlencoded';

  const data = 'client_id=' + CLIENT_ID +
    '&client_secret=' + CLIENT_SECRET +
    '&grant_type=authorization_code' +
    '&code=' + encodeURIComponent(code) +
    '&code_verifier=' + PKCE_VERIFIER +
    '&redirect_uri=https%3A%2F%2Fapp-api.pixiv.net%2Fweb%2Fv1%2Fusers%2Fauth%2Fpixiv%2Fcallback' +
    '&include_policy=true';

  const res = await pyroNet.request({
    url: url,
    method: 'POST',
    headers: headers,
    body: data
  });

  const status = res ? (res.status != null ? res.status : res.statusCode) : 0;
  if (status === 200) {
    const body = parseJsonBody(res) || {};
    _accessToken = body.access_token || '';
    _refreshToken = body.refresh_token || '';
    if (config) config.refresh_token = _refreshToken;
    if (_refreshToken) {
      await pyroStorage.set('pixiv_refresh_token', _refreshToken);
    }
    return true;
  }
  return false;
}

async function _ensureAuth(config) {
  let inputToken = config ? config.refresh_token : null;
  if (!inputToken) {
    inputToken = await pyroStorage.get('pixiv_refresh_token');
  }
  if (!inputToken || String(inputToken) === '') {
    return false;
  }
  if (_accessToken !== '') return true;

  const success = await _tryRefreshToken(String(inputToken), config);
  if (success) return true;

  return await _tryAuthCode(String(inputToken), config);
}

function _rewriteUrl(url) {
  if (!isCN) return url;
  if (url == null) return '';
  const domains = Object.keys(IP_MAP);
  for (let i = 0; i < domains.length; i++) {
    const domain = domains[i];
    if (String(url).indexOf(domain) !== -1) {
      return String(url).replace(domain, IP_MAP[domain]);
    }
  }
  return url;
}

function _getHostHeader(url) {
  if (!isCN) return {};
  if (url == null) return {};
  const domains = Object.keys(IP_MAP);
  for (let i = 0; i < domains.length; i++) {
    const domain = domains[i];
    if (String(url).indexOf(IP_MAP[domain]) !== -1) {
      return { Host: domain };
    }
  }
  return {};
}

function _mapEntity(item) {
  if (!item || !item.image_urls) return null;
  let base = item.image_urls.large != null ? item.image_urls.large : item.image_urls.medium;
  if (item.meta_single_page && item.meta_single_page.original_image_url != null) {
    base = item.meta_single_page.original_image_url;
  }
  if (item.page_count > 1 && Array.isArray(item.meta_pages) && item.meta_pages.length > 0 && item.meta_pages[0].image_urls) {
    base = item.meta_pages[0].image_urls.original;
  }

  const finalUrl = _rewriteUrl(base);
  const headers = {
    'Referer': 'https://www.pixiv.net/',
    'User-Agent': DEFAULT_USER_AGENT
  };
  const hostMap = _getHostHeader(finalUrl);
  if (hostMap.Host != null) headers.Host = hostMap.Host;

  const userObj = item.user || {};
  const userAvatar = userObj.profile_image_urls ? (userObj.profile_image_urls.medium || '') : '';
  const tagList = [];
  if (Array.isArray(item.tags)) {
    for (let i = 0; i < item.tags.length; i++) {
      if (item.tags[i] && item.tags[i].name != null) {
        tagList.push(item.tags[i].name);
      }
    }
  }

  return {
    id: String(item.id),
    url: finalUrl,
    thumbnail: finalUrl,
    title: item.title != null ? item.title : 'Untitled',
    author: userObj.name != null ? userObj.name : 'Unknown',
    authorAvatar: _rewriteUrl(userAvatar),
    httpHeaders: headers,
    is_nsfw: item.x_restrict != null && item.x_restrict > 0,
    tags: tagList
  };
}

async function search(query, page, options) {
  let finalQuery = (query != null ? String(query) : '').trim();
  if (finalQuery === 'random') finalQuery = '';

  const cfg = (options && options.config) ? options.config : (options || {});
  if (!cfg) return [];

  const success = await _ensureAuth(cfg);
  if (!success) return [];

  const params = {
    filter: 'for_android',
    include_translated_tag_results: 'true',
    merge_plain_keyword_results: 'true'
  };
  let endpoint = '/v1/illust/recommended';

  if (finalQuery !== '') {
    if (finalQuery.indexOf('author:') === 0) {
      endpoint = '/v1/user/illusts';
      params.user_id = finalQuery.substring(7);
      params.type = 'illust';
    } else {
      endpoint = '/v1/search/illust';
      params.word = finalQuery;
      params.search_target = 'partial_match_for_tags';
      params.sort = 'date_desc';
    }
  } else {
    params.content_type = 'illust';
  }

  const baseUrl = 'https://app-api.pixiv.net';
  const queryString = Object.keys(params).map(function (k) {
    return encodeURIComponent(k) + '=' + encodeURIComponent(params[k]);
  }).join('&');
  let finalUrl = baseUrl + endpoint + '?' + queryString;
  const headers = await _getAuthHeaders();

  if (isCN) {
    finalUrl = finalUrl.replace('app-api.pixiv.net', IP_MAP['app-api.pixiv.net']);
    headers['Host'] = 'app-api.pixiv.net';
  }

  const res = await pyroNet.request({
    url: finalUrl,
    method: 'GET',
    headers: headers
  });

  const status = res ? (res.status != null ? res.status : res.statusCode) : 0;
  if (status !== 200) return [];

  const body = parseJsonBody(res);
  const list = body ? body.illusts : null;
  if (!Array.isArray(list)) return [];

  const wallpapers = [];
  for (let i = 0; i < list.length; i++) {
    const w = _mapEntity(list[i]);
    if (w != null) wallpapers.push(w);
  }
  return wallpapers;
}

globalThis.manifest = manifest;
globalThis.init = init;
globalThis.getConfigSchema = getConfigSchema;
globalThis.search = search;
