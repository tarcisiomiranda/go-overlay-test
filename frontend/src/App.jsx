import { useState, useEffect } from 'react'

function App() {
  const [health, setHealth] = useState(null)
  const [users, setUsers] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)

  useEffect(() => {
    fetchData()
  }, [])

  const fetchData = async () => {
    setLoading(true)
    setError(null)

    try {
      // Fetch health status
      const healthRes = await fetch('/api/health')
      const healthData = await healthRes.json()
      setHealth(healthData)

      // Fetch users
      const usersRes = await fetch('/api/users')
      const usersData = await usersRes.json()
      setUsers(usersData)
    } catch (err) {
      setError(err.message)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100">
      <div className="container mx-auto px-4 py-8">
        {/* Header */}
        <header className="text-center mb-12">
          <h1 className="text-5xl font-bold text-indigo-900 mb-4">
            Go-Overlay Demo
          </h1>
          <p className="text-lg text-gray-600">
            FastAPI Backend + React Frontend + Bun Server
          </p>
          <div className="mt-4 inline-flex items-center gap-2 px-4 py-2 bg-white rounded-full shadow-md">
            <div className={`w-3 h-3 rounded-full ${health?.status === 'healthy' ? 'bg-green-500 animate-pulse' : 'bg-gray-400'}`}></div>
            <span className="text-sm font-medium text-gray-700">
              {health?.status === 'healthy' ? 'System Healthy' : 'Loading...'}
            </span>
          </div>
        </header>

        {/* Main Content */}
        <div className="max-w-4xl mx-auto">
          {/* Health Status Card */}
          <div className="bg-white rounded-lg shadow-lg p-6 mb-6">
            <h2 className="text-2xl font-semibold text-gray-800 mb-4 flex items-center">
              <svg className="w-6 h-6 mr-2 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
              API Health Status
            </h2>
            <div className="bg-gray-50 rounded p-4">
              <pre className="text-sm text-gray-700">
                {JSON.stringify(health, null, 2)}
              </pre>
            </div>
          </div>

          {/* Users List Card */}
          <div className="bg-white rounded-lg shadow-lg p-6">
            <div className="flex justify-between items-center mb-4">
              <h2 className="text-2xl font-semibold text-gray-800 flex items-center">
                <svg className="w-6 h-6 mr-2 text-indigo-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />
                </svg>
                Users from API
              </h2>
              <button
                onClick={fetchData}
                disabled={loading}
                className="px-4 py-2 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 transition-colors disabled:bg-gray-400 flex items-center gap-2"
              >
                <svg className={`w-4 h-4 ${loading ? 'animate-spin' : ''}`} fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
                </svg>
                Refresh
              </button>
            </div>

            {error && (
              <div className="bg-red-50 border-l-4 border-red-500 p-4 mb-4">
                <p className="text-red-700">Error: {error}</p>
              </div>
            )}

            {loading ? (
              <div className="text-center py-8">
                <div className="inline-block animate-spin rounded-full h-12 w-12 border-b-2 border-indigo-600"></div>
                <p className="mt-4 text-gray-600">Loading...</p>
              </div>
            ) : (
              <div className="grid gap-4">
                {users.map((user) => (
                  <div
                    key={user.id}
                    className="flex items-center p-4 bg-gradient-to-r from-indigo-50 to-blue-50 rounded-lg hover:shadow-md transition-shadow"
                  >
                    <div className="w-12 h-12 bg-indigo-600 rounded-full flex items-center justify-center text-white font-bold text-lg mr-4">
                      {user.name.charAt(0)}
                    </div>
                    <div>
                      <h3 className="text-lg font-semibold text-gray-800">{user.name}</h3>
                      <p className="text-sm text-gray-500">User ID: {user.id}</p>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>

          {/* Info Footer */}
          <div className="mt-8 text-center text-gray-600">
            <p className="text-sm">
              This demo shows <span className="font-semibold text-indigo-600">go-overlay</span> managing:
            </p>
            <div className="flex justify-center gap-4 mt-2 flex-wrap">
              <span className="px-3 py-1 bg-white rounded-full text-sm shadow">FastAPI (Port 8000)</span>
              <span className="px-3 py-1 bg-white rounded-full text-sm shadow">React + Vite</span>
              <span className="px-3 py-1 bg-white rounded-full text-sm shadow">Bun Server (Port 3000)</span>
              <span className="px-3 py-1 bg-white rounded-full text-sm shadow">Caddy Reverse Proxy</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default App
