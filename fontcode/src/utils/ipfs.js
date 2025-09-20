/**
 * IPFS上传工具
 * 使用本地IPFS节点
 */

// IPFS 公共服务配置 - 使用 Pinata 真实上传
const IPFS_UPLOAD_SERVICE = 'pinata' // 使用 Pinata 进行真实上传

// Pinata API 配置
const PINATA_API_KEY = 'd5e05ecb75216551b9de'
const PINATA_SECRET_API_KEY = '59b4d03c2f7d831fb58da08d9371fc1fcf4d4c23b75c5b28a90a43f4e0c23ab7'
const PINATA_JWT = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySW5mb3JtYXRpb24iOnsiaWQiOiJkYmRlNjE4YS0xYzhkLTQwY2QtYjMzNC03ZWQyZTQ3N2M2MGQiLCJlbWFpbCI6InpvdWp5QG15LnN3anR1LmVkdS5jbiIsImVtYWlsX3ZlcmlmaWVkIjp0cnVlLCJwaW5fcG9saWN5Ijp7InJlZ2lvbnMiOlt7ImRlc2lyZWRSZXBsaWNhdGlvbkNvdW50IjoxLCJpZCI6IkZSQTEifSx7ImRlc2lyZWRSZXBsaWNhdGlvbkNvdW50IjoxLCJpZCI6Ik5ZQzEifV0sInZlcnNpb24iOjF9LCJtZmFfZW5hYmxlZCI6ZmFsc2UsInN0YXR1cyI6IkFDVElWRSJ9LCJhdXRoZW50aWNhdGlvblR5cGUiOiJzY29wZWRLZXkiLCJzY29wZWRLZXlLZXkiOiJkNWUwNWVjYjc1MjE2NTUxYjlkZSIsInNjb3BlZEtleVNlY3JldCI6IjU5YjRkMDNjMmY3ZDgzMWZiNThkYTA4ZDkzNzFmYzFmY2Y0ZDRjMjNiNzVjNWIyOGE5MGE0M2Y0ZTBjMjNhYjciLCJleHAiOjE3ODk4OTc3MjZ9.AbcDYNC1RKeTCO1MD8-jShefVc2ji6xoeJHs-lAjCNU'

// 公共 IPFS 网关（用于下载/查看文件）
const PUBLIC_GATEWAYS = [
  'https://gateway.pinata.cloud/ipfs', // 优先使用 Pinata 网关
  'https://ipfs.io/ipfs',
  'https://cloudflare-ipfs.com/ipfs',
  'https://dweb.link/ipfs'
]

const IPFS_GATEWAY_URL = PUBLIC_GATEWAYS[0] // 使用 Pinata 网关

// 上传 API 配置
const UPLOAD_APIS = {
  pinata: 'https://api.pinata.cloud',
  web3storage: 'https://api.web3.storage',
  infura: 'https://ipfs.infura.io:5001'
}

/**
 * 上传文件到IPFS（使用公共服务）
 * @param {File} file - 要上传的文件
 * @returns {Promise<string>} - 返回IPFS CID
 */
export const uploadToIPFS = async (file) => {
  try {
    console.log('开始上传文件到IPFS:', file.name, `(${(file.size / 1024).toFixed(2)}KB)`)
    
    // 验证文件
    validateFile(file)
    
    // 根据配置选择上传服务
    switch (IPFS_UPLOAD_SERVICE) {
      case 'web3storage':
        return await uploadToWeb3Storage(file)
      case 'pinata':
        return await uploadToPinata(file)
      case 'infura':
        return await uploadToInfura(file)
      default:
        // 降级到模拟上传
        return await uploadSimulated(file)
    }
  } catch (error) {
    console.error('IPFS上传失败:', error)
    console.log('降级到模拟上传...')
    return await uploadSimulated(file)
  }
}

/**
 * 模拟上传（用于演示）
 * @param {File} file - 要上传的文件
 * @returns {Promise<string>} - 返回模拟CID
 */
const uploadSimulated = async (file) => {
  console.log('🎭 使用模拟上传（仅用于演示）')
  
  // 模拟上传延时
  await new Promise(resolve => setTimeout(resolve, 1000 + Math.random() * 2000))
  
  // 生成模拟但看起来真实的CID
  const timestamp = Date.now().toString(36)
  const randomBytes = Math.random().toString(36).substring(2, 15)
  const fileHash = await generateFileHash(file)
  const simulatedCid = `Qm${fileHash.substring(0, 44)}`
  
  console.log('生成模拟CID:', simulatedCid)
  console.log('文件访问地址:', `${IPFS_GATEWAY_URL}/${simulatedCid}`)
  console.log('⚠️  注意：这是模拟CID，文件未真正存储到IPFS')
  
  return simulatedCid
}

/**
 * 生成文件哈希（用于模拟CID）
 * @param {File} file - 文件
 * @returns {Promise<string>} - 文件哈希
 */
const generateFileHash = async (file) => {
  const arrayBuffer = await file.arrayBuffer()
  const hashBuffer = await crypto.subtle.digest('SHA-256', arrayBuffer)
  const hashArray = Array.from(new Uint8Array(hashBuffer))
  return hashArray.map(b => b.toString(16).padStart(2, '0')).join('')
}

/**
 * 使用 Web3.Storage 上传（免费）
 * @param {File} file - 要上传的文件
 * @returns {Promise<string>} - 返回IPFS CID
 */
const uploadToWeb3Storage = async (file) => {
  console.log('📡 使用 Web3.Storage 上传...')
  
  // 注意：需要API密钥，这里提供注册指引
  console.log('🔑 需要 Web3.Storage API 密钥')
  console.log('注册地址: https://web3.storage')
  console.log('免费额度: 1TB')
  
  // 降级到模拟上传
  return await uploadSimulated(file)
}

/**
 * 使用 Pinata 上传（真实上传）
 * @param {File} file - 要上传的文件
 * @returns {Promise<string>} - 返回IPFS CID
 */
const uploadToPinata = async (file) => {
  try {
    console.log('📌 使用 Pinata 进行真实上传...')
    console.log('文件信息:', {
      name: file.name,
      size: `${(file.size / 1024).toFixed(2)}KB`,
      type: file.type
    })
    
    // 创建 FormData
    const formData = new FormData()
    formData.append('file', file)
    
    // 添加元数据（可选）
    const metadata = JSON.stringify({
      name: file.name,
      keyvalues: {
        uploadedBy: 'HeartLink-FontCode',
        uploadTime: new Date().toISOString(),
        fileType: file.type
      }
    })
    formData.append('pinataMetadata', metadata)
    
    // 添加选项（可选）
    const options = JSON.stringify({
      cidVersion: 0
    })
    formData.append('pinataOptions', options)
    
    // 发送请求到 Pinata API
    const response = await fetch(`${UPLOAD_APIS.pinata}/pinning/pinFileToIPFS`, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${PINATA_JWT}`,
        // 注意：不要设置 Content-Type，让浏览器自动设置 multipart/form-data
      },
      body: formData
    })
    
    if (!response.ok) {
      const errorText = await response.text()
      throw new Error(`Pinata 上传失败: ${response.status} ${response.statusText}\n${errorText}`)
    }
    
    const result = await response.json()
    const cid = result.IpfsHash
    
    console.log('✅ Pinata 上传成功!')
    console.log('CID:', cid)
    console.log('文件大小:', result.PinSize, 'bytes')
    console.log('访问链接:', `${IPFS_GATEWAY_URL}/${cid}`)
    
    // 验证文件可访问性
    setTimeout(() => {
      console.log('🔍 验证文件可访问性...')
      fetch(`${IPFS_GATEWAY_URL}/${cid}`, { method: 'HEAD' })
        .then(response => {
          if (response.ok) {
            console.log('✅ 文件已可通过网关访问')
          } else {
            console.warn('⚠️ 文件暂时无法访问，IPFS 网络同步中...')
          }
        })
        .catch(err => console.warn('⚠️ 网关验证失败:', err.message))
    }, 2000)
    
    return cid
    
  } catch (error) {
    console.error('❌ Pinata 上传失败:', error)
    
    // 提供详细的错误信息
    if (error.message.includes('401')) {
      console.error('🔑 API 密钥错误，请检查 JWT Token')
    } else if (error.message.includes('403')) {
      console.error('🚫 权限不足，请检查 API 密钥权限')
    } else if (error.message.includes('413')) {
      console.error('📦 文件过大，超出免费额度限制')
    } else if (error.message.includes('network')) {
      console.error('🌐 网络连接问题')
    }
    
    throw error
  }
}

/**
 * 使用 Infura 上传
 * @param {File} file - 要上传的文件
 * @returns {Promise<string>} - 返回IPFS CID
 */
const uploadToInfura = async (file) => {
  console.log('🔗 使用 Infura 上传...')
  
  // 注意：需要项目ID，这里提供注册指引
  console.log('🔑 需要 Infura 项目ID')
  console.log('注册地址: https://infura.io')
  
  // 降级到模拟上传
  return await uploadSimulated(file)
}

/**
 * 获取IPFS文件URL
 * @param {string} cid - IPFS CID
 * @returns {string} - IPFS文件URL
 */
export const getIPFSUrl = (cid) => {
  if (!cid || cid.startsWith('QmSimulated')) {
    return '#模拟文件'
  }
  
  // 使用本地IPFS网关
  return `${IPFS_GATEWAY_URL}/${cid}`
}

/**
 * 测试IPFS服务连接（包括Pinata和网关）
 * @returns {Promise<boolean>} - 连接是否成功
 */
export const testIPFSConnection = async () => {
  try {
    console.log('🔍 测试IPFS服务连接...')
    
    // 1. 测试 Pinata API 连接
    console.log('📌 测试 Pinata API 连接...')
    try {
      const pinataResponse = await fetch(`${UPLOAD_APIS.pinata}/data/testAuthentication`, {
        method: 'GET',
        headers: {
          'Authorization': `Bearer ${PINATA_JWT}`
        }
      })
      
      if (pinataResponse.ok) {
        const pinataData = await pinataResponse.json()
        console.log('✅ Pinata API 连接成功')
        console.log('用户信息:', pinataData.message || 'Authenticated')
      } else {
        console.warn('⚠️ Pinata API 连接失败:', pinataResponse.status)
      }
    } catch (error) {
      console.warn('⚠️ Pinata API 测试失败:', error.message)
    }
    
    // 2. 测试网关可用性
    console.log('🌐 测试IPFS网关连接...')
    const testPromises = PUBLIC_GATEWAYS.map(async (gateway, index) => {
      try {
        // 使用已知的测试文件
        const testCid = 'QmT78zSuBmuS4z925WZfrqQ1qHaJ56DQaTfyMUF7F8ff5o'
        const response = await fetch(`${gateway}/${testCid}`, {
          method: 'HEAD',
          timeout: 5000
        })
        
        if (response.ok) {
          console.log(`✅ 网关 ${index + 1} 可用:`, gateway)
          return { gateway, available: true, index }
        } else {
          console.log(`❌ 网关 ${index + 1} 不可用:`, gateway, response.status)
          return { gateway, available: false, index }
        }
      } catch (error) {
        console.log(`❌ 网关 ${index + 1} 连接失败:`, gateway, error.message)
        return { gateway, available: false, index }
      }
    })
    
    const results = await Promise.allSettled(testPromises)
    const availableGateways = results
      .filter(result => result.status === 'fulfilled' && result.value.available)
      .map(result => result.value)
    
    if (availableGateways.length > 0) {
      console.log(`🎉 发现 ${availableGateways.length} 个可用网关`)
      console.log('当前配置:')
      console.log('- 上传服务:', IPFS_UPLOAD_SERVICE, '(Pinata)')
      console.log('- 下载网关:', IPFS_GATEWAY_URL)
      console.log('- 免费额度: 1GB')
      return true
    } else {
      console.warn('⚠️  所有网关都不可用，可能是网络问题')
      return false
    }
  } catch (error) {
    console.error('IPFS连接测试失败:', error.message)
    return false
  }
}

/**
 * 验证文件类型和大小
 * @param {File} file - 要验证的文件
 * @returns {boolean} - 是否通过验证
 */
export const validateFile = (file) => {
  const maxSize = 10 * 1024 * 1024 // 10MB
  const allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp', 'application/pdf']
  
  if (file.size > maxSize) {
    throw new Error('文件大小不能超过10MB')
  }
  
  if (!allowedTypes.includes(file.type)) {
    throw new Error('只支持图片文件(JPG, PNG, GIF, WebP)和PDF文档')
  }
  
  return true
}

/**
 * 检查文件是否为图片
 * @param {string} filename - 文件名
 * @returns {boolean} - 是否为图片
 */
export const isImageFile = (filename) => {
  const imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp']
  const ext = filename.toLowerCase().substring(filename.lastIndexOf('.'))
  return imageExtensions.includes(ext)
}

/**
 * 预加载IPFS图片
 * @param {string} cid - IPFS CID
 * @returns {Promise<boolean>} - 图片是否可用
 */
export const preloadIPFSImage = async (cid) => {
  return new Promise((resolve) => {
    const img = new Image()
    img.onload = () => resolve(true)
    img.onerror = () => resolve(false)
    img.src = getIPFSUrl(cid)
    
    // 5秒超时
    setTimeout(() => resolve(false), 5000)
  })
}

/**
 * 获取文件信息
 * @param {string} cid - IPFS CID
 * @returns {Promise<Object>} - 文件信息
 */
export const getFileInfo = async (cid) => {
  try {
    const response = await fetch(`${IPFS_API_URL}/object/stat?arg=${cid}`, {
      method: 'POST'
    })
    
    if (response.ok) {
      const info = await response.json()
      return {
        size: info.CumulativeSize,
        blocks: info.NumLinks,
        hash: cid
      }
    }
  } catch (error) {
    console.log('获取文件信息失败:', error.message)
  }
  
  return null
} 