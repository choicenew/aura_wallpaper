const PLUGIN_ID = 'community.source.deviantart';
const PLUGIN_NAME = 'DeviantArt';
const PLUGIN_VERSION = '1.14.0';
const BASE_URL = 'https://www.deviantart.com';

const DEFAULT_USER_AGENT = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

function manifest() {
  return {
    id: PLUGIN_ID,
    name: PLUGIN_NAME,
    version: PLUGIN_VERSION,
    description: 'DeviantArt (3-Level + Offset Fix)',
    author: 'Community',
    icon: 'https://st.deviantart.net/icon/deviantart/48/deviantart.png',
    languages: ['en'],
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
      default: 'https://www.deviantart.com',
      hint: 'Change this if the API endpoint changes'
    },
    {
      key: 'headers',
      type: 'hidden',
      default: {
        'user-agent': DEFAULT_USER_AGENT
      }
    },
    {
      key: 'api_key',
      type: 'text',
      label: 'API Key',
      default: '',
      hint: 'Optional: API Key for authentication'
    },
    {
      key: 'allow_navigation',
      type: 'bool',
      label: 'Allow Navigation',
      default: true,
      hint: 'Allow redirects (important for Cloudflare)'
    },
    {
      key: 'sorting',
      type: 'text',
      label: 'Sorting',
      default: 'recent',
      hint: 'Sort order: recent, trending, popular'
    },
    {
      key: 'is_nsfw',
      type: 'bool',
      label: 'Show NSFW',
      default: false
    },
    {
      key: 'login_url',
      type: 'hidden',
      default: 'https://www.deviantart.com/users/login'
    },
    {
      key: 'max_preload',
      type: 'number',
      label: 'Max Preload Batches',
      default: 3,
      hint: 'Max pages to buffer ahead (default: 3)'
    }
  ];
}

function findAuthor(usersMap, authorRaw) {
  if (authorRaw == null) return null;
  if (typeof authorRaw === 'object' && !Array.isArray(authorRaw)) return authorRaw;

  const searchKey = String(authorRaw).toLowerCase();
  if (usersMap[searchKey] != null) return usersMap[searchKey];

  const keys = Object.keys(usersMap);
  for (let i = 0; i < keys.length; i++) {
    const u = usersMap[keys[i]];
    if (!u) continue;

    if (u.username != null && String(u.username).toLowerCase() === searchKey) return u;
    if (u.userId != null && String(u.userId) === searchKey) return u;
    if (u.useridUuid != null && String(u.useridUuid).toLowerCase() === searchKey) return u;
  }
  return null;
}

function extractInitialState(htmlText) {
  if (!htmlText) return null;
  const html = String(htmlText);
  const varName = '__INITIAL_STATE__';
  const stateIndex = html.indexOf(varName);
  if (stateIndex === -1) return null;

  const parseMarker = 'JSON.parse(';
  const parseIndex = html.indexOf(parseMarker, stateIndex);
  if (parseIndex === -1) return null;

  const quoteStartIndex = parseIndex + parseMarker.length;
  let currentIndex = quoteStartIndex + 1;
  let endIndex = -1;

  while (true) {
    const potentialEnd = html.indexOf('"', currentIndex);
    if (potentialEnd === -1) break;
    let backslashCount = 0;
    let p = potentialEnd - 1;
    while (p >= quoteStartIndex && html.substring(p, p + 1) === '\\') {
      backslashCount++;
      p--;
    }
    if (backslashCount % 2 === 0) {
      endIndex = potentialEnd;
      break;
    } else {
      currentIndex = potentialEnd + 1;
    }
  }

  if (endIndex === -1) return null;

  const rawLiteral = html.substring(quoteStartIndex, endIndex + 1);
  const fixedLiteral = rawLiteral.replace(/\\'/g, "'");
  try {
    const cleanString = JSON.parse(fixedLiteral);
    if (cleanString == null) return null;
    return typeof cleanString === 'string' ? JSON.parse(cleanString) : cleanString;
  } catch (_) {
    return null;
  }
}

function buildMediaUrl(media) {
  if (!media) return '';
  const baseUri = media.baseUri;
  if (!baseUri) return '';
  const prettyName = media.prettyName != null ? String(media.prettyName) : '';
  let token = '';
  if (Array.isArray(media.token) && media.token.length > 0) {
    token = String(media.token[0]);
  } else if (typeof media.token === 'string') {
    token = media.token;
  }

  let bestTypePath = '';
  let maxW = 0;
  if (Array.isArray(media.types)) {
    for (let i = 0; i < media.types.length; i++) {
      const t = media.types[i] || {};
      const w = t.w;
      const c = t.c;
      if (w != null && c != null && typeof w === 'number') {
        if (w > maxW) {
          maxW = w;
          bestTypePath = String(c);
        }
      }
    }
  }

  let imageUrl = '';
  if (bestTypePath !== '' && prettyName !== '') {
    imageUrl = String(baseUri) + bestTypePath.replace(/<prettyName>/g, prettyName);
  } else {
    imageUrl = String(baseUri);
  }

  if (token !== '' && imageUrl.indexOf('token=') === -1) {
    const connector = imageUrl.indexOf('?') === -1 ? '?' : '&';
    imageUrl = imageUrl + connector + 'token=' + token;
  }
  return imageUrl;
}

async function search(query, page, options) {
  const q = (query != null ? String(query) : '').trim();
  const p = (page != null && page > 0) ? Number(page) : 1;
  const cfg = (options && options.config) ? options.config : (options || {});
  const baseUrl = (cfg.base_url && String(cfg.base_url).trim() !== '') ? String(cfg.base_url).trim().replace(/\/+$/, '') : BASE_URL;

  let url = '';
  let mode = 'home';
  let targetAuthor = '';
  let targetFolderId = '';
  let offsetStep = 10;

  if (q.indexOf('folder:') === 0) {
    mode = 'folder_view';
    const parts = q.split(':');
    if (parts.length >= 3) {
      targetAuthor = parts[1];
      targetFolderId = parts[2];
    }
    offsetStep = 24;
    const offset = (p - 1) * offsetStep;

    if (targetFolderId === '-1') {
      url = baseUrl + '/' + targetAuthor + '/gallery/all?offset=' + String(offset);
    } else if (targetFolderId === '-2') {
      url = baseUrl + '/' + targetAuthor + '/gallery?offset=' + String(offset);
    } else {
      url = baseUrl + '/' + targetAuthor + '/gallery/' + targetFolderId + '?offset=' + String(offset);
    }
  } else if (q.indexOf('author:') === 0) {
    mode = 'gallery_root';
    targetAuthor = q.substring(7);
    offsetStep = 25;
    const offset = (p - 1) * offsetStep;
    url = baseUrl + '/' + targetAuthor + '/gallery?offset=' + String(offset);
  } else if (q !== '' && q !== 'random') {
    mode = 'search';
    offsetStep = 20;
    const offset = (p - 1) * offsetStep;
    url = baseUrl + '/search?q=' + encodeURIComponent(q) + '&offset=' + String(offset);
  } else {
    mode = 'home';
    offsetStep = 24;
    const offset = (p - 1) * offsetStep;
    url = baseUrl + '/daily-deviations?offset=' + String(offset);
  }

  const headers = {
    'User-Agent': DEFAULT_USER_AGENT,
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8'
  };
  const waitForOptions = mode === 'gallery_root' ? '#sub-folder-gallery' : '[data-testid="thumb"]';

  const response = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: headers,
    waitFor: waitForOptions
  });

  const html = response ? (typeof response.body === 'string' ? response.body : (typeof response.data === 'string' ? response.data : '')) : '';
  if (!html) return [];

  const data = extractInitialState(html);
  if (!data) return [];

  const entities = data['@@entities'];
  if (!entities) return [];

  const deviations = entities.deviation || {};
  const usersMap = entities.user || {};

  let foldersMap = entities.galleryFolder || entities.galleryFolders || entities.gallery_folders || {};
  const streams = data['@@streams'] || {};
  const results = [];

  let hasFolderStream = Object.prototype.hasOwnProperty.call(streams, 'GALLERY_FOLDER_IDS_STREAM');
  if (!hasFolderStream) {
    const streamKeys = Object.keys(streams);
    for (let i = 0; i < streamKeys.length; i++) {
      if (streamKeys[i].toLowerCase().indexOf('folder_ids') !== -1) {
        hasFolderStream = true;
        break;
      }
    }
  }

  if (hasFolderStream && mode !== 'gallery_root' && mode !== 'folder_view') {
    mode = 'gallery_root';
    if (targetAuthor === '') {
      const folderValues = Object.values(foldersMap);
      if (folderValues.length > 0) {
        const firstF = folderValues[0];
        const ownerId = firstF ? firstF.owner : null;
        if (ownerId != null) {
          const owner = usersMap[String(ownerId)];
          if (owner && owner.username) targetAuthor = String(owner.username);
        }
      }
    }
  }

  if (mode === 'gallery_root') {
    if (p > 1) return [];

    let authorAvatarUrl = '';
    const authorObj = findAuthor(usersMap, targetAuthor);
    if (authorObj != null) {
      authorAvatarUrl = authorObj.usericon != null ? String(authorObj.usericon) : '';
    }

    let folderStream = streams.GALLERY_FOLDER_IDS_STREAM;
    if (!folderStream) {
      const streamKeys = Object.keys(streams);
      for (let i = 0; i < streamKeys.length; i++) {
        if (streamKeys[i].toLowerCase().indexOf('folder_ids') !== -1) {
          folderStream = streams[streamKeys[i]];
          break;
        }
      }
    }

    if (folderStream && Array.isArray(folderStream.items)) {
      const seenFids = {};
      const uniqueFids = [];
      for (let i = 0; i < folderStream.items.length; i++) {
        const fid = folderStream.items[i];
        const sIdx = String(fid);
        if (!seenFids[sIdx]) {
          seenFids[sIdx] = true;
          uniqueFids.push(fid);
        }
      }

      const keysList = Object.keys(foldersMap);
      const valuesList = Object.values(foldersMap);
      for (let i = 0; i < uniqueFids.length; i++) {
        const fStr = String(uniqueFids[i]);
        let folderData = foldersMap[fStr];
        if (!folderData) {
          for (let j = 0; j < keysList.length; j++) {
            if (String(keysList[j]) === fStr) {
              folderData = foldersMap[keysList[j]];
              break;
            }
          }
        }
        if (!folderData) {
          for (let j = 0; j < valuesList.length; j++) {
            const v = valuesList[j];
            if (v && v.folderId != null && String(v.folderId) === fStr) {
              folderData = v;
              break;
            }
          }
        }

        if (folderData) {
          const fOwnerId = folderData.owner;
          let isOwnerMatch = true;
          if (fOwnerId != null && authorObj != null && authorObj.userId != null) {
            if (String(fOwnerId) !== String(authorObj.userId)) {
              isOwnerMatch = false;
            }
          }
          if (!isOwnerMatch) continue;

          const name = folderData.name != null ? String(folderData.name) : 'Untitled Folder';
          const size = folderData.totalItemCount != null ? folderData.totalItemCount : 0;
          const thumbId = folderData.thumb;
          const safeName = name.trim().replace(/ /g, '-').toLowerCase();
          const folderUrl = baseUrl + '/' + targetAuthor + '/gallery/' + fStr + '/' + safeName;
          let imageUrl = '';

          if (thumbId != null) {
            const tItem = deviations[String(thumbId)];
            if (tItem && tItem.media) {
              imageUrl = buildMediaUrl(tItem.media);
            }
          }

          const dTitle = name + ' (' + String(size) + ')';
          results.push({
            id: 'folder:' + folderUrl,
            title: dTitle,
            tags: [name],
            url: imageUrl,
            thumbnail: imageUrl,
            author: targetAuthor,
            authorAvatar: authorAvatarUrl,
            authorUrl: 'https://www.deviantart.com/' + targetAuthor,
            description: 'Folder',
            views_count: size,
            originUrl: folderUrl
          });
        }
      }
    }
    return results;
  }

  let targetStreamId = '';
  const streamKeys = Object.keys(streams);
  if (mode === 'folder_view') {
    for (let i = 0; i < streamKeys.length; i++) {
      if (streamKeys[i].toLowerCase().indexOf('folder-deviations') === 0) {
        targetStreamId = streamKeys[i];
        break;
      }
    }
  }
  if (targetStreamId === '') {
    let bestScore = -1;
    for (let i = 0; i < streamKeys.length; i++) {
      const sk = streamKeys[i];
      const lowerSk = sk.toLowerCase();
      if (lowerSk.indexOf('session') !== -1) continue;
      if (lowerSk.indexOf('folder_ids') !== -1) continue;
      if (lowerSk.indexOf('recommended') !== -1) continue;
      const s = streams[sk];
      if (!s || !Array.isArray(s.items) || s.items.length === 0) continue;
      let score = 0;
      for (let j = 0; j < s.items.length; j++) {
        if (deviations[String(s.items[j])] != null) {
          score++;
        }
      }
      if (score > bestScore) {
        bestScore = score;
        targetStreamId = sk;
      }
    }
  }

  const stream = streams[targetStreamId];
  if (!stream || !Array.isArray(stream.items)) return results;

  const seenIds = {};
  const uniqueIds = [];
  for (let i = 0; i < stream.items.length; i++) {
    const idStr = String(stream.items[i]);
    if (!seenIds[idStr]) {
      seenIds[idStr] = true;
      uniqueIds.push(idStr);
    }
  }

  for (let i = 0; i < uniqueIds.length; i++) {
    const id = uniqueIds[i];
    const item = deviations[id];
    if (!item) continue;

    const deviationId = String(item.deviationId != null ? item.deviationId : id);
    let title = item.title != null ? item.title : (item.name != null ? item.name : (item.subject != null ? item.subject : 'Untitled'));
    const publishedAt = item.publishedTime != null ? item.publishedTime : '';

    const authorInfo = findAuthor(usersMap, item.author);
    const aName = authorInfo && authorInfo.username != null ? String(authorInfo.username) : 'Unknown';
    const aAvatar = authorInfo && authorInfo.usericon != null ? String(authorInfo.usericon) : '';

    const imageUrl = buildMediaUrl(item.media);
    if (imageUrl !== '') {
      results.push({
        id: deviationId,
        url: imageUrl,
        thumbnail: imageUrl,
        title: title,
        author: aName,
        authorAvatar: aAvatar,
        authorUrl: 'https://www.deviantart.com/' + aName,
        images: [imageUrl],
        description: title,
        views_count: item.stats ? item.stats.views : 0,
        likes_count: item.stats ? item.stats.favourites : 0,
        published_at: publishedAt
      });
    }
  }
  return results;
}

async function getDetail(id, options) {
  if (id == null) return null;
  const strId = String(id);
  if (strId.indexOf('folder:') !== 0) return null;

  let url = '';
  let author = '';
  if (strId.indexOf('folder:https') === 0) {
    url = strId.substring(7);
  } else {
    const parts = strId.split(':');
    if (parts.length < 3) return null;
    author = parts[1];
    const folderId = parts[2];
    if (folderId === '-1') {
      url = 'https://www.deviantart.com/' + author + '/gallery/all';
    } else if (folderId === '-2') {
      url = 'https://www.deviantart.com/' + author + '/gallery';
    } else {
      url = 'https://www.deviantart.com/' + author + '/gallery/' + folderId;
    }
  }

  const headers = {
    'User-Agent': DEFAULT_USER_AGENT,
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8'
  };
  const response = await pyroNet.request({
    url: url,
    method: 'GET',
    headers: headers,
    waitFor: '[data-testid="thumb"]'
  });

  const html = response ? (typeof response.body === 'string' ? response.body : (typeof response.data === 'string' ? response.data : '')) : '';
  if (!html) return null;

  const data = extractInitialState(html);
  if (!data) return null;

  const entities = data['@@entities'];
  if (!entities) return null;
  const deviations = entities.deviation || {};
  const streams = data['@@streams'] || {};
  const streamKeys = Object.keys(streams);

  let targetStreamId = '';
  for (let i = 0; i < streamKeys.length; i++) {
    if (streamKeys[i].toLowerCase().indexOf('folder-deviations') === 0) {
      targetStreamId = streamKeys[i];
      break;
    }
  }
  if (targetStreamId === '') {
    for (let i = 0; i < streamKeys.length; i++) {
      const k = streamKeys[i];
      if (k.indexOf('folder_ids') === -1 && streams[k] && Array.isArray(streams[k].items) && streams[k].items.length > 0) {
        targetStreamId = k;
        break;
      }
    }
  }
  if (targetStreamId === '') return null;

  const stream = streams[targetStreamId];
  const itemIds = Array.isArray(stream.items) ? stream.items : [];
  const images = [];
  for (let i = 0; i < itemIds.length; i++) {
    const d = deviations[String(itemIds[i])];
    if (d && d.media) {
      const imgUrl = buildMediaUrl(d.media);
      if (imgUrl !== '') images.push(imgUrl);
    }
  }

  return {
    title: 'Folder View',
    description: 'Folder Contents',
    images: images,
    author: author,
    authorAvatar: '',
    url: url
  };
}

globalThis.manifest = manifest;
globalThis.init = init;
globalThis.getConfigSchema = getConfigSchema;
globalThis.search = search;
globalThis.getDetail = getDetail;
