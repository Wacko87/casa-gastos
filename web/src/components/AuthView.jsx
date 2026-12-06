import { useState } from 'react';
import { api, setToken } from '../api';

export default function AuthView({ onAuthSuccess }) {
  const [mode, setMode] = useState('login');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      const res =
        mode === 'register'
          ? await api.register({ name, email, password })
          : await api.login({ email, password });
      setToken(res.token);
      onAuthSuccess(res);
    } catch (err) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#F2F4F8] flex items-center justify-center p-4">
      <div className="soft-card w-full max-w-md p-7 space-y-6">
        <div className="flex items-center gap-3">
          <img src="/favicon.svg" alt="CasaGastos" className="w-11 h-11 rounded-2xl shadow-sm" />
          <div>
            <h1 className="text-xl font-bold text-[#0F172A]">CasaGastos</h1>
            <p className="text-xs text-[#64748B]">Control compartido de hogar e invernadero</p>
          </div>
        </div>

        <div className="grid grid-cols-2 gap-1 p-1 bg-[#F2F4F8] rounded-2xl">
          <button
            type="button"
            onClick={() => { setMode('login'); setError(''); }}
            className={`py-2 rounded-xl text-xs font-semibold cursor-pointer ${
              mode === 'login' ? 'bg-white text-[#0F172A] shadow-xs' : 'text-[#64748B]'
            }`}
          >
            Iniciar sesión
          </button>
          <button
            type="button"
            onClick={() => { setMode('register'); setError(''); }}
            className={`py-2 rounded-xl text-xs font-semibold cursor-pointer ${
              mode === 'register' ? 'bg-white text-[#0F172A] shadow-xs' : 'text-[#64748B]'
            }`}
          >
            Crear cuenta
          </button>
        </div>

        {error && <p className="text-sm text-[#EF4444] bg-red-50 p-3 rounded-2xl">{error}</p>}

        <form onSubmit={handleSubmit} className="space-y-3.5">
          {mode === 'register' && (
            <div>
              <label className="block text-xs font-medium text-[#64748B] mb-1">Tu nombre</label>
              <input
                required
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Ej. Óscar"
                className="w-full px-3.5 py-2.5 rounded-2xl bg-[#F2F4F8] text-sm"
              />
            </div>
          )}

          <div>
            <label className="block text-xs font-medium text-[#64748B] mb-1">Email</label>
            <input
              required
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="tu@email.com"
              className="w-full px-3.5 py-2.5 rounded-2xl bg-[#F2F4F8] text-sm"
            />
          </div>

          <div>
            <label className="block text-xs font-medium text-[#64748B] mb-1">Contraseña</label>
            <input
              required
              type="password"
              minLength={6}
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Mínimo 6 caracteres"
              className="w-full px-3.5 py-2.5 rounded-2xl bg-[#F2F4F8] text-sm"
            />
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full py-2.5 rounded-2xl text-white text-sm font-semibold cursor-pointer disabled:opacity-50"
            style={{ background: 'linear-gradient(145deg, #0A66C2 0%, #2563EB 100%)' }}
          >
            {loading ? 'Entrando...' : mode === 'register' ? 'Crear cuenta' : 'Entrar'}
          </button>
        </form>
      </div>
    </div>
  );
}
